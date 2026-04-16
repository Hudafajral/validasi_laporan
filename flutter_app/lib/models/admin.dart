class AppSettings {
  final int tolerance;
  final String paymentMode; // A/B
  final String pdfTemplateJson;

  AppSettings({required this.tolerance, required this.paymentMode, required this.pdfTemplateJson});

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        tolerance: (j['tolerance'] ?? 0) as int,
        paymentMode: (j['payment_mode'] ?? 'A').toString(),
        pdfTemplateJson: (j['pdf_template_json'] ?? '{}').toString(),
      );

  Map<String, dynamic> toJson() => {
        'tolerance': tolerance,
        'payment_mode': paymentMode,
        'pdf_template_json': pdfTemplateJson,
      };
}

class AuditLog {
  final int id;
  final String action;
  final String payloadJson;
  final String createdAt;

  AuditLog({required this.id, required this.action, required this.payloadJson, required this.createdAt});

  factory AuditLog.fromJson(Map<String, dynamic> j) => AuditLog(
        id: j['id'],
        action: (j['action'] ?? '').toString(),
        payloadJson: (j['payload_json'] ?? '').toString(),
        createdAt: (j['created_at'] ?? '').toString(),
      );
}
