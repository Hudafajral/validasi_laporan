class Session {
  final int id;
  final String reportDate;
  final String status;
  final String createdAt;

  Session({required this.id, required this.reportDate, required this.status, required this.createdAt});

  factory Session.fromJson(Map<String, dynamic> j) => Session(
        id: j['id'],
        reportDate: (j['report_date'] ?? '').toString(),
        status: (j['status'] ?? '').toString(),
        createdAt: (j['created_at'] ?? '').toString(),
      );
}

class ValidationResult {
  final double debitPdf;
  final double debitScreenshot;
  final double tunaiPdf;
  final double tunaiInputNet;
  final double debitDiff;
  final double tunaiDiff;
  final bool isValid;

  ValidationResult({
    required this.debitPdf,
    required this.debitScreenshot,
    required this.tunaiPdf,
    required this.tunaiInputNet,
    required this.debitDiff,
    required this.tunaiDiff,
    required this.isValid,
  });

  factory ValidationResult.fromJson(Map<String, dynamic> j) => ValidationResult(
        debitPdf: (j['debit_pdf'] ?? 0).toDouble(),
        debitScreenshot: (j['debit_ss'] ?? 0).toDouble(),
        tunaiPdf: (j['tunai_pdf'] ?? 0).toDouble(),
        tunaiInputNet: (j['tunai_input_net'] ?? 0).toDouble(),
        debitDiff: (j['debit_diff'] ?? 0).toDouble(),
        tunaiDiff: (j['tunai_diff'] ?? 0).toDouble(),
        isValid: (j['is_valid'] ?? false) == true,
      );
}
