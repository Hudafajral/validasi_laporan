class CreditSummary {
  final int id;
  final int sessionId;
  final String date;
  final double totalAmount;
  final String? note;

  CreditSummary({required this.id, required this.sessionId, required this.date, required this.totalAmount, this.note});

  factory CreditSummary.fromJson(Map<String, dynamic> j) => CreditSummary(
        id: j['id'],
        sessionId: j['session_id'],
        date: (j['date'] ?? '').toString(),
        totalAmount: (j['total_amount'] ?? 0).toDouble(),
        note: j['note']?.toString(),
      );
}

class Debtor {
  final int id;
  final int creditSummaryId;
  final String name;
  final double amount;
  final String status;

  Debtor({required this.id, required this.creditSummaryId, required this.name, required this.amount, required this.status});

  factory Debtor.fromJson(Map<String, dynamic> j) => Debtor(
        id: j['id'],
        creditSummaryId: j['credit_summary_id'],
        name: (j['name'] ?? '').toString(),
        amount: (j['amount'] ?? 0).toDouble(),
        status: (j['status'] ?? 'BELUM_LUNAS').toString(),
      );
}
