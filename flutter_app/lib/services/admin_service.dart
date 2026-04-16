import 'api_client.dart';
import '../models/admin.dart';
import '../models/user.dart';

class AdminService {
  final ApiClient client;
  AdminService(this.client);

  Future<User> createUser({required String email, required String password, required String role}) async {
    final res = await client.dio.post('/admin/users', data: {'email': email, 'password': password, 'role': role});
    return User.fromJson(res.data);
  }

  Future<void> disableUser(int userId) async {
    await client.dio.patch('/admin/users/$userId/disable');
  }

  Future<void> resetPassword(int userId, String newPassword) async {
    await client.dio.post('/admin/users/$userId/reset-password', data: {'new_password': newPassword});
  }

  Future<AppSettings> getSettings() async {
    final res = await client.dio.get('/admin/settings');
    return AppSettings.fromJson(res.data);
  }

  Future<void> updateSettings(AppSettings s) async {
    await client.dio.put('/admin/settings', data: s.toJson());
  }

  Future<List<AuditLog>> audit() async {
    final res = await client.dio.get('/admin/audit');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(AuditLog.fromJson).toList();
  }
}
