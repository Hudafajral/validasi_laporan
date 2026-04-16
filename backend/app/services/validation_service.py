from sqlalchemy.orm import Session
from sqlalchemy import func
from app.models.pdf_report import PdfReport
from app.models.transfer_image import TransferImage
from app.models.cash_transaction import CashTransaction
from app.models.validation_result import ValidationResult
from app.services.template_service import get_settings
from app.models.transfer_entry import TransferEntry


def compute_cash_net(db: Session, session_id: int) -> int:
    items = db.query(CashTransaction).filter(CashTransaction.session_id == session_id).all()
    cash_in = sum(x.amount for x in items if x.type == "IN")
    cash_out = sum(x.amount for x in items if x.type == "OUT")
    return cash_in - cash_out

def compute_transfer_sum(db: Session, session_id: int) -> int:
    total = (
        db.query(func.coalesce(func.sum(TransferEntry.amount), 0))
        .filter(TransferEntry.session_id == session_id)
        .filter(TransferEntry.tx_type == "CR")   # ✅ hanya CR
        .scalar()
    )
    return int(total or 0)

def run_validation(db: Session, session_id: int) -> ValidationResult:
    st = get_settings(db)
    tolerance = int(st.tolerance or 0)

    pdf = db.query(PdfReport).filter(PdfReport.session_id == session_id).first()
    totals = pdf.totals_json if pdf else {}
    debit_pdf = int(totals.get("total_debit_pdf") or 0)
    tunai_pdf = int(totals.get("total_tunai_pdf") or 0)

    debit_ss = compute_transfer_sum(db, session_id)
    tunai_net = compute_cash_net(db, session_id)

    debit_diff = debit_ss - debit_pdf
    tunai_diff = tunai_net - tunai_pdf

    # valid kalau abs(diff) <= tolerance
    is_valid = (abs(debit_diff) <= tolerance) and (abs(tunai_diff) <= tolerance)

    vr = db.query(ValidationResult).filter(ValidationResult.session_id == session_id).first()
    if not vr:
        vr = ValidationResult(session_id=session_id)
        db.add(vr)

    vr.debit_pdf = debit_pdf
    vr.debit_ss = debit_ss
    vr.tunai_pdf = tunai_pdf
    vr.tunai_input_net = tunai_net
    vr.debit_diff = debit_diff
    vr.tunai_diff = tunai_diff
    vr.is_valid = is_valid

    db.commit()
    db.refresh(vr)
    return vr
