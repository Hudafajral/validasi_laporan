import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';
import '../services/credit_service.dart';
import 'auth_provider.dart';
import '../models/credit.dart';

final creditServiceProvider = Provider<CreditService>((ref) {
  final token = ref.watch(authProvider).token;
  return CreditService(ApiClient(token: token));
});

final creditsByDateProvider = FutureProvider.family<List<CreditSummary>, int>((ref, sessionId) async {
  return ref.read(creditServiceProvider).byDate(sessionId: sessionId);
});

final debtorsProvider = FutureProvider.family<List<Debtor>, int>((ref, creditSummaryId) async {
  return ref.read(creditServiceProvider).debtors(creditSummaryId);
});
