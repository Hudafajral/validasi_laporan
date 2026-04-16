import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/auth_provider.dart';
import '../state/sessions_provider.dart';
// import '../core/widgets.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authN = ref.read(authProvider.notifier);
    final auth = ref.watch(authProvider);
    final sessionsAsync = ref.watch(sessionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => ref.read(sessionsProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh),
          ),
          if (authN.isAdmin)
            TextButton(
              onPressed: () => context.push('/admin'),
              child: const Text('Admin'),
            ),
          TextButton(
            onPressed: () => authN.logout(),
            child: Text('Logout (${auth.user?.email ?? ''})'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/sessions/new'),
        child: const Icon(Icons.add),
      ),
      body: sessionsAsync.when(
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final s = items[i];
            return ListTile(
              title: Text('Session #${s.id} — ${s.reportDate}'),
              subtitle: Text('Status: ${s.status} • ${s.createdAt}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/sessions/${s.id}'),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Error: $e'),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.read(sessionsProvider.notifier).refresh(),
                child: const Text('Retry'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
