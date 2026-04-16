import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';
import '../services/admin_service.dart';
import 'auth_provider.dart';
import '../models/admin.dart';

final adminServiceProvider = Provider<AdminService>((ref) {
  final token = ref.watch(authProvider).token;
  return AdminService(ApiClient(token: token));
});

final settingsProvider = FutureProvider<AppSettings>((ref) async {
  return ref.read(adminServiceProvider).getSettings();
});

final auditProvider = FutureProvider<List<AuditLog>>((ref) async {
  return ref.read(adminServiceProvider).audit();
});
