// import 'package:dio/dio.dart';
import 'api_client.dart';
import '../models/user.dart';

class AuthService {
  final ApiClient client;
  AuthService(this.client);

  Future<String> login({required String email, required String password}) async {
    final res = await client.dio.post('/auth/login', data: {
      'username': email,
      'password': password,
    });
    return (res.data['access_token'] ?? '').toString();
  }

  Future<void> logout() async {
    await client.dio.post('/auth/logout');
  }

  Future<User> me() async {
    final res = await client.dio.get('/auth/me');
    return User.fromJson(res.data);
  }
}
