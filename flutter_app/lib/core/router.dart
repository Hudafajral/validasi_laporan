import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../state/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/session_create_screen.dart';
import '../screens/session_detail_screen.dart';
import '../screens/upload_pdf_screen.dart';
import '../screens/upload_transfers_screen.dart';
import '../screens/cash_input_screen.dart';
import '../screens/validation_result_screen.dart';
import '../screens/credits_by_date_screen.dart';
import '../screens/credit_debtors_screen.dart';
import '../screens/manual_correction_screen.dart';

import '../screens/admin/admin_home_screen.dart';
import '../screens/admin/user_management_screen.dart';
import '../screens/admin/settings_screen.dart';
import '../screens/admin/audit_log_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(ref.watch(authProvider.notifier).stream),
    redirect: (context, state) {
      final isLoggingIn = state.matchedLocation == '/login';
      final loggedIn = auth.token != null;

      if (!loggedIn) return isLoggingIn ? null : '/login';
      if (loggedIn && isLoggingIn) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/', builder: (_, __) => const DashboardScreen()),
      GoRoute(path: '/sessions/new', builder: (_, __) => const SessionCreateScreen()),
      GoRoute(
        path: '/sessions/:id',
        builder: (_, s) => SessionDetailScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/sessions/:id/upload-pdf',
        builder: (_, s) => UploadPdfScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/sessions/:id/upload-transfers',
        builder: (_, s) => UploadTransfersScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/sessions/:id/cash',
        builder: (_, s) => CashInputScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/sessions/:id/validate',
        builder: (_, s) => ValidationResultScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/sessions/:id/credits',
        builder: (_, s) => CreditsByDateScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/credits/:creditId/debtors',
        builder: (_, s) => CreditDebtorsScreen(creditSummaryId: int.parse(s.pathParameters['creditId']!)),
      ),
      GoRoute(
        path: '/sessions/:id/manual-correction',
        builder: (_, s) => ManualCorrectionScreen(sessionId: int.parse(s.pathParameters['id']!)),
      ),

      // Admin routes
      GoRoute(path: '/admin', builder: (_, __) => const AdminHomeScreen()),
      GoRoute(path: '/admin/users', builder: (_, __) => const UserManagementScreen()),
      GoRoute(path: '/admin/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/admin/audit', builder: (_, __) => const AuditLogScreen()),
    ],
    errorBuilder: (_, state) => Scaffold(
      appBar: AppBar(title: const Text('Not Found')),
      body: Center(child: Text(state.error.toString())),
    ),
  );
});

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}
