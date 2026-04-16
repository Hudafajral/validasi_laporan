import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../models/user.dart';

class AuthState {
  final String? token;
  final User? user;
  final bool loading;

  const AuthState({this.token, this.user, this.loading = false});

  AuthState copyWith({String? token, User? user, bool? loading}) =>
      AuthState(token: token ?? this.token, user: user ?? this.user, loading: loading ?? this.loading);
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) => AuthNotifier(ref));

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref ref;
  final _ctrl = StreamController<void>.broadcast();
  Stream<void> get eventStream => _ctrl.stream;

  AuthNotifier(this.ref) : super(const AuthState()) {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final sp = await SharedPreferences.getInstance();
    final token = sp.getString('token');
    if (token != null && token.isNotEmpty) {
      state = state.copyWith(token: token);
      await refreshMe();
    }
    _ctrl.add(null);
  }

  ApiClient _client() => ApiClient(token: state.token);

  Future<void> login(String email, String password) async {
    state = state.copyWith(loading: true);
    try {
      final auth = AuthService(ApiClient());
      final token = await auth.login(email: email, password: password);
      final sp = await SharedPreferences.getInstance();
      await sp.setString('token', token);
      state = state.copyWith(token: token, loading: false);
      await refreshMe();
    } finally {
      state = state.copyWith(loading: false);
      _ctrl.add(null);
    }
  }

  Future<void> refreshMe() async {
    if (state.token == null) return;
    final me = await AuthService(_client()).me();
    state = state.copyWith(user: me);
    _ctrl.add(null);
  }

  Future<void> logout() async {
    final token = state.token;
    state = const AuthState(loading: true);
    try {
      if (token != null) {
        await AuthService(ApiClient(token: token)).logout();
      }
    } catch (_) {
      // ignore
    } finally {
      final sp = await SharedPreferences.getInstance();
      await sp.remove('token');
      state = const AuthState();
      _ctrl.add(null);
    }
  }

  bool get isAdmin => (state.user?.role.toUpperCase() ?? '') == 'ADMIN';
}
