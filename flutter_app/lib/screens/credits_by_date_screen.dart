import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/credits_provider.dart';

class CreditsByDateScreen extends ConsumerWidget {
  final int sessionId;
  const CreditsByDateScreen({super.key, required this.sessionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(creditsByDateProvider(sessionId));
    return Scaffold(
      appBar: AppBar(title: const Text('Kredit per Tanggal')),
      body: async.when(
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final c = items[i];
            return ListTile(
              title: Text('${c.date} — Total: ${c.totalAmount}'),
              subtitle: Text(c.note ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/credits/${c.id}/debtors'),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
