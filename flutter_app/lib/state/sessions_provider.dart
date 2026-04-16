import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import 'auth_provider.dart';
import '../models/session.dart';

final sessionServiceProvider = Provider<SessionService>((ref) {
  final token = ref.watch(authProvider).token;
  return SessionService(ApiClient(token: token));
});

final sessionsProvider = AsyncNotifierProvider<SessionsNotifier, List<Session>>(SessionsNotifier.new);

class SessionsNotifier extends AsyncNotifier<List<Session>> {
  @override
  Future<List<Session>> build() async {
    final svc = ref.read(sessionServiceProvider);
    return svc.listSessions();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => ref.read(sessionServiceProvider).listSessions());
  }

  Future<Session> create(String reportDate) async {
    final s = await ref.read(sessionServiceProvider).createSession(reportDate: reportDate);
    await refresh();
    return s;
  }
}
