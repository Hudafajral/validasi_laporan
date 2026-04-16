import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../core/widgets.dart';
import '../state/credits_provider.dart';
import '../services/api_client.dart';
import '../services/credit_service.dart';
import '../state/auth_provider.dart';

class CreditDebtorsScreen extends ConsumerWidget {
  final int creditSummaryId;
  const CreditDebtorsScreen({super.key, required this.creditSummaryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(debtorsProvider(creditSummaryId));
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Debitur')),
      body: async.when(
        data: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (_, i) {
            final d = items[i];
            return ListTile(
              title: Text('${d.name} — ${d.amount}'),
              subtitle: Text('Status: ${d.status}'),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  final method = v;
                  final ok = await showConfirmDialog(context, 'Konfirmasi', 'Tandai lunas dengan $method?');
                  if (!ok) return;

                  try {
                    final token = ref.read(authProvider).token;
                    final svc = CreditService(ApiClient(token: token));
                    final paidAt = DateFormat("yyyy-MM-ddTHH:mm:ss").format(DateTime.now());
                    await svc.payDebtor(
                      debtorId: d.id,
                      method: method,
                      amount: d.amount,
                      paidAtIso: paidAt,
                    );
                    ref.invalidate(debtorsProvider(creditSummaryId));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pembayaran tersimpan')));
                    }
                  } catch (e) {
                    if (context.mounted) {
                      await showErrorDialog(context, ApiClient.humanError(e));
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'CASH', child: Text('Bayar CASH')),
                  PopupMenuItem(value: 'DEBIT', child: Text('Bayar DEBIT')),
                ],
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
