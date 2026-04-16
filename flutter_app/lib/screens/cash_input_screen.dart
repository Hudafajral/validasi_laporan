import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/widgets.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import '../state/auth_provider.dart';

class CashInputScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const CashInputScreen({super.key, required this.sessionId});

  @override
  ConsumerState<CashInputScreen> createState() => _CashInputScreenState();
}

class _CashInputScreenState extends ConsumerState<CashInputScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String _type = 'IN';
  bool _loading = false;

  final List<Map<String, dynamic>> _items = [];

  double _net() {
    double sum = 0;
    for (final it in _items) {
      final a = (it['amount'] as num).toDouble();
      final t = it['type'] as String;
      sum += (t == 'IN') ? a : -a;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    final net = _net();
    return Scaffold(
      appBar: AppBar(title: const Text('Cash IN/OUT')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _type,
                      items: const [
                        DropdownMenuItem(value: 'IN', child: Text('IN')),
                        DropdownMenuItem(value: 'OUT', child: Text('OUT')),
                      ],
                      onChanged: (v) => setState(() => _type = v ?? 'IN'),
                      decoration: const InputDecoration(labelText: 'Type'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Amount'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(controller: _note, decoration: const InputDecoration(labelText: 'Note (optional)')),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    final a = double.tryParse(_amount.text.trim()) ?? 0;
                    if (a <= 0) return;
                    setState(() {
                      _items.add({'type': _type, 'amount': a, 'note': _note.text.trim()});
                      _amount.clear();
                      _note.clear();
                    });
                  },
                  child: const Text('Tambah'),
                ),
              ),
              const SizedBox(height: 8),
              Align(alignment: Alignment.centerLeft, child: Text('Net: $net')),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final it = _items[i];
                    return ListTile(
                      title: Text('${it['type']} - ${it['amount']}'),
                      subtitle: Text('${it['note'] ?? ''}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => setState(() => _items.removeAt(i)),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    setState(() => _loading = true);
                    try {
                      final token = ref.read(authProvider).token;
                      final svc = SessionService(ApiClient(token: token));
                      await svc.saveCashTransactions(widget.sessionId, _items);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cash saved')));
                      Navigator.of(context).pop();
                    } catch (e) {
                      if (!context.mounted) return;
                      await showErrorDialog(context, ApiClient.humanError(e));
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  },
                  child: const Text('Simpan ke server'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
