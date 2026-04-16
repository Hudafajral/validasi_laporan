import 'package:dio/dio.dart';
import '../core/config.dart';

class ApiClient {
  final Dio dio;

  ApiClient._(this.dio);

  factory ApiClient({String? token}) {
    final d = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    d.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );

    return ApiClient._(d);
  }

  static String humanError(Object e) {
    if (e is DioException) {
      final msg = e.response?.data?.toString() ?? e.message ?? 'Network error';
      return msg;
    }
    return e.toString();
  }
}
