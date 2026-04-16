# import re
# from typing import List, Dict, Optional
# from app.utils.money import parse_idr_to_int

# DATE_RE = re.compile(r"^\d{1,2}/\d{1,2}/\d{4}$")
# AMOUNT_RE = re.compile(r"^\d[\d\.,]*$")


import re
from typing import List, Dict, Optional
from app.utils.money import parse_idr_to_int

DATE_RE = re.compile(r"^\d{1,2}/\d{1,2}/\d{4}$")
AMOUNT_RE = re.compile(r"^\d[\d\.,]*$")

AMT_IN_LINE = re.compile(r'(\d{1,3}(?:[.,]\d{3})+(?:[.,]\d{2})?)')

# batas aman agar saldo/angka noise kebuang
MAX_TX = 20_000_000      # 20 juta
MIN_TX = 1_000           # 1 ribu


def _pick_amount(cands: List[int]) -> Optional[int]:
    if not cands:
        return None

    # filter noise
    c2 = [x for x in cands if MIN_TX <= x <= MAX_TX]
    if not c2:
        # kalau semua kebuang, fallback ambil yang terkecil (lebih aman daripada terbesar)
        return min(cands)

    # kalau ada beberapa, ambil yang PALING KECIL di range (saldo biasanya besar)
    # tapi kalau nominal transaksi kamu sering besar (jutaan), ini tetap aman karena range MAX_TX 20jt
    return min(c2)

def extract_amount_from_block(block_lines: list[str]) -> int:
    # ambil angka PALING BAWAH yang bentuknya 302,000.00 / 302000.00 / 970,500.00
    for line in reversed(block_lines):
        m = AMT_IN_LINE.search(line)
        if not m:
            continue
        raw = m.group(1)
        raw2 = raw.replace(".", "").replace(",", "")
        if len(raw2) >= 3:
            return int(raw2[:-2])  # buang 2 digit desimal "00"
    return 0

def is_tx_header(line: str) -> bool:
    u = line.upper()
    return ("TRSF" in u) and ("E-BANKING" in u or "EBANKING" in u)

def parse_bca_mutasi(text: str) -> List[Dict]:
    lines = [l.strip() for l in (text or "").splitlines() if l.strip()]
    out: List[Dict] = []

    i = 0
    while i < len(lines):
        if not is_tx_header(lines[i]):
            i += 1
            continue

        header = lines[i].upper()
        u = header.upper()
        tx_type = "CR" if " CR" in u else ("DB" if (" DB" in u or " 08" in u or "0B" in u) else None)


        # ambil block sampai ketemu header transaksi berikutnya ATAU footer saldo
        block_lines: List[str] = []
        j = i + 1
        while j < len(lines) and not is_tx_header(lines[j]):
            u = lines[j].upper()
            # stop jika masuk bagian footer
            if "SALDO AWAL" in u or "SALDO AKHIR" in u or "KREDIT MUTASI" in u or "MUTASI DEBET" in u:
                break
            block_lines.append(lines[j])
            j += 1

        # kalau tx_type gak kebaca, coba cari CR/DB di dalam block 1-2 baris pertama
        if tx_type is None:
            head2 = " ".join(block_lines[:3]).upper()
            if " CR" in head2:
                tx_type = "CR"
            elif " DB" in head2:
                tx_type = "DB"
            else:
                i = j
                continue

        # name: baris uppercase yang bukan noise
        name: Optional[str] = None
        for s in block_lines:
            if re.match(r"^[A-Z][A-Z\s\.\-]{4,}$", s):
                bad = ["BASIS", "DATA", "MUTASI", "TRSF", "BCA", "E-BANKING", "EBANKING"]
                if not any(b in s.upper() for b in bad):
                    name = s.strip()
                    break

        # note: baris yang ada huruf kecil
        note: Optional[str] = None
        for s in block_lines:
            if re.search(r"[a-z]", s) and len(s) >= 6:
                note = s.strip()
                break

        amount = extract_amount_from_block(block_lines)

        # filter: jangan masukkan saldo akhir sebagai transaksi
        if amount and amount >= 6_000_000 and ("SALDO" in " ".join(lines[max(i-3,0):min(i+20,len(lines))]).upper()):
            # kalau area sekitar ada kata SALDO, skip
            amount = 0

        if amount:
            out.append({
                "tx_type": tx_type,
                "amount": int(amount),
                "name": name,
                "note": note,
            })

        i = j

    return out
