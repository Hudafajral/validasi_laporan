import 'api_client.dart';
import '../models/credit.dart';

class CreditService {
  final ApiClient client;
  CreditService(this.client);

  Future<List<CreditSummary>> byDate({required int sessionId}) async {
    final res = await client.dio.get('/credits/by-date', queryParameters: {'session_id': sessionId});
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(CreditSummary.fromJson).toList();
  }

  Future<List<Debtor>> debtors(int creditSummaryId) async {
    final res = await client.dio.get('/credits/$creditSummaryId/debtors');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(Debtor.fromJson).toList();
  }

  Future<void> payDebtor({
    required int debtorId,
    required String method,
    required double amount,
    required String paidAtIso,
  }) async {
    await client.dio.post('/credits/debtors/$debtorId/pay', data: {
      'method': method,
      'amount': amount,
      'paid_at': paidAtIso,
    });
  }
}
