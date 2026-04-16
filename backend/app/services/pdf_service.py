from __future__ import annotations

from typing import Dict, List, Tuple
import re
import pdfplumber
from sqlalchemy.orm import Session

from app.services.ocr_service import configure_tesseract
from app.utils.money import parse_idr_to_int
from app.services.template_service import get_settings


# =============================
# TEXT EXTRACTION
# =============================

def extract_text_pdfplumber(pdf_path: str) -> str:
    text_parts: List[str] = []
    with pdfplumber.open(pdf_path) as pdf:
        for page in pdf.pages:
            t = page.extract_text() or ""
            text_parts.append(t)
    return "\n".join(text_parts)


def extract_text_ocr_fallback(pdf_path: str) -> str:
    """
    OCR per halaman: render jadi image via pdfplumber -> to_image
    """
    configure_tesseract()
    text_parts: List[str] = []

    with pdfplumber.open(pdf_path) as pdf:
        for page in pdf.pages:
            im = page.to_image(resolution=200).original  # PIL image

            import numpy as np
            import cv2
            from PIL import Image
            import pytesseract

            arr = np.array(im)
            gray = cv2.cvtColor(arr, cv2.COLOR_RGB2GRAY)
            thr = cv2.adaptiveThreshold(
                gray,
                255,
                cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
                cv2.THRESH_BINARY,
                31,
                2
            )
            pil = Image.fromarray(thr)
            t = pytesseract.image_to_string(pil, lang="eng")
            text_parts.append(t)

    return "\n".join(text_parts)


# =============================
# PARSING TOTALS
# =============================

def parse_totals_from_text(template: dict, text: str) -> Dict[str, int]:
    """
    Khusus laporan seperti xReport:
    Ambil angka dari baris:
      TOTAL : 47 4.055.500 2.810.500 258.000 987.000 0

    Arti:
      47         -> jumlah transaksi (DIABAIKAN)
      4.055.500  -> TOTAL PENJUALAN (DIAMBIL)
      2.810.500  -> tunai
      258.000    -> kredit
      987.000    -> debit
      0          -> kartu kredit (opsional)
    """

    # Ambil baris TOTAL terakhir (kadang ada TOTAL di tempat lain)
    total_lines = re.findall(
        r"^TOTAL\s*:.*$",
        text,
        flags=re.IGNORECASE | re.MULTILINE
    )
    if not total_lines:
        return {
            "total_sales_pdf": 0,
            "total_tunai_pdf": 0,
            "total_kredit_pdf": 0,
            "total_debit_pdf": 0,
        }

    line = total_lines[-1].strip()

    # Ambil semua angka di baris
    # contoh hasil: ['47','4.055.500','2.810.500','258.000','987.000','0']
    numbers = re.findall(r"\d[\d\.,]*", line)

    # Minimal butuh 5 angka: jumlah_trx, total_sales, tunai, kredit, debit
    if len(numbers) < 5:
        return {
            "total_sales_pdf": 0,
            "total_tunai_pdf": 0,
            "total_kredit_pdf": 0,
            "total_debit_pdf": 0,
        }

    # Index mapping (yang diabaikan hanya numbers[0])
    # 0 = jumlah transaksi -> DIABAIKAN
    # 1 = total penjualan  -> DIAMBIL
    # 2 = tunai            -> DIAMBIL
    # 3 = kredit           -> DIAMBIL
    # 4 = debit            -> DIAMBIL
    total_sales_s = numbers[1]
    tunai_s = numbers[2]
    kredit_s = numbers[3]
    debit_s = numbers[4]

    return {
        "total_sales_pdf": parse_idr_to_int(total_sales_s),
        "total_tunai_pdf": parse_idr_to_int(tunai_s),
        "total_kredit_pdf": parse_idr_to_int(kredit_s),
        "total_debit_pdf": parse_idr_to_int(debit_s),
    }


# =============================
# CREDIT TABLE PARSING
# =============================

def parse_credit_table(template: dict, text: str) -> List[dict]:
    """
    MVP heuristic:
    - cari baris yang cocok regex 'summary' (tanggal + amount + note)
    - note bisa berisi detail debitur yang dipisah ';' atau ',' dengan pola "Nama 10000"
    """
    rows_tpl = (template or {}).get("credit_rows", {})
    summary_pat = rows_tpl.get(
        "summary",
        r"(?P<date>\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})\s+(?P<amount>(?:Rp)?\s*[0-9\.\,]+)\s*(?P<note>.*)$"
    )
    debtor_pat = rows_tpl.get(
        "debtor",
        r"(?P<name>[A-Za-z0-9\-\_\.\s]{2,})\s+(?P<amount>(?:Rp)?\s*[0-9\.\,]+)$"
    )

    out: List[dict] = []
    for line in text.splitlines():
        line = line.strip()
        if not line:
            continue

        m = re.match(summary_pat, line, flags=re.IGNORECASE)
        if not m:
            continue

        date_s = m.group("date")
        amt = parse_idr_to_int(m.group("amount"))
        note = (m.group("note") or "").strip()

        debtors: List[dict] = []
        if note:
            parts = re.split(r"[;,]\s*", note)
            for p in parts:
                p = p.strip()
                dm = re.match(debtor_pat, p, flags=re.IGNORECASE)
                if dm:
                    debtors.append({
                        "name": dm.group("name").strip(),
                        "amount": parse_idr_to_int(dm.group("amount")),
                    })

        out.append({
            "date": normalize_date(date_s),
            "total_amount": amt,
            "note": note,
            "debtors": debtors
        })
    return out


def normalize_date(s: str) -> str:
    # dd/mm/yyyy or dd-mm-yy -> yyyy-mm-dd
    s = s.replace("-", "/")
    parts = s.split("/")
    if len(parts) != 3:
        return s
    d, m, y = parts
    if len(y) == 2:
        y = "20" + y
    return f"{y.zfill(4)}-{m.zfill(2)}-{d.zfill(2)}"


# =============================
# MAIN ENTRY
# =============================

def extract_pdf_report(db: Session, pdf_path: str) -> Tuple[dict, str, list]:
    settings_obj = get_settings(db)
    template = settings_obj.pdf_template_json or {}

    text = extract_text_pdfplumber(pdf_path)
    totals = parse_totals_from_text(template, text)

    # jika semua total 0, fallback OCR
    if (
        totals.get("total_sales_pdf", 0) == 0
        and totals.get("total_tunai_pdf", 0) == 0
        and totals.get("total_debit_pdf", 0) == 0
        and totals.get("total_kredit_pdf", 0) == 0
    ):
        text = extract_text_ocr_fallback(pdf_path)
        totals = parse_totals_from_text(template, text)

    credit_rows = parse_credit_table(template, text)
    return totals, text, credit_rows
