import 'dart:io';
import 'package:dio/dio.dart';
import 'api_client.dart';
import '../models/session.dart';

class SessionService {
  final ApiClient client;
  SessionService(this.client);

  Future<Session> createSession({required String reportDate}) async {
    final res = await client.dio.post('/sessions', data: {'report_date': reportDate});
    return Session.fromJson(res.data);
  }

  Future<List<Session>> listSessions() async {
    final res = await client.dio.get('/sessions');
    final list = (res.data as List).cast<Map<String, dynamic>>();
    return list.map(Session.fromJson).toList();
  }

  Future<Map<String, dynamic>> getSession(int id) async {
    final res = await client.dio.get('/sessions/$id');
    return (res.data as Map<String, dynamic>);
  }

  Future<void> uploadPdf(int sessionId, File pdfFile) async {
    final form = FormData.fromMap({
      'file': await MultipartFile.fromFile(pdfFile.path, filename: pdfFile.uri.pathSegments.last),
    });
    await client.dio.post('/sessions/$sessionId/upload-pdf', data: form);
  }

  Future<void> uploadTransfers(int sessionId, List<File> images) async {
    final files = <MultipartFile>[];
    for (final f in images) {
      files.add(await MultipartFile.fromFile(f.path, filename: f.uri.pathSegments.last));
    }
    final form = FormData.fromMap({'files': files});
    await client.dio.post('/sessions/$sessionId/upload-transfers', data: form);
  }

  Future<void> saveCashTransactions(int sessionId, List<Map<String, dynamic>> items) async {
    await client.dio.post('/sessions/$sessionId/cash-transactions', data: {'items': items});
  }

  Future<ValidationResult> runValidation(int sessionId) async {
    final res = await client.dio.post('/sessions/$sessionId/run-validation');
    return ValidationResult.fromJson(res.data);
  }
}
