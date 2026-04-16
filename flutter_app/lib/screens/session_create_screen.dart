import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/sessions_provider.dart';
import '../core/widgets.dart';
import 'package:intl/intl.dart';

class SessionCreateScreen extends ConsumerStatefulWidget {
  const SessionCreateScreen({super.key});

  @override
  ConsumerState<SessionCreateScreen> createState() => _SessionCreateScreenState();
}

class _SessionCreateScreenState extends ConsumerState<SessionCreateScreen> {
  final _date = TextEditingController(text: DateFormat('yyyy-MM-dd').format(DateTime.now()));
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Session')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: _date,
                decoration: const InputDecoration(labelText: 'Tanggal laporan (YYYY-MM-DD)'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    setState(() => _loading = true);
                    try {
                      final s = await ref.read(sessionsProvider.notifier).create(_date.text.trim());
                      if (!context.mounted) return;
                      context.go('/sessions/${s.id}');
                    } catch (e) {
                      if (!context.mounted) return;
                      await showErrorDialog(context, e.toString());
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  },
                  child: const Text('Buat'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
