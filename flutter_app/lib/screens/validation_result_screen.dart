import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/widgets.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import '../state/auth_provider.dart';
import '../models/session.dart';

class ValidationResultScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const ValidationResultScreen({super.key, required this.sessionId});

  @override
  ConsumerState<ValidationResultScreen> createState() => _ValidationResultScreenState();
}

class _ValidationResultScreenState extends ConsumerState<ValidationResultScreen> {
  bool _loading = false;
  ValidationResult? _res;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Validation Result')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    setState(() => _loading = true);
                    try {
                      final token = ref.read(authProvider).token;
                      final svc = SessionService(ApiClient(token: token));
                      final r = await svc.runValidation(widget.sessionId);
                      setState(() => _res = r);
                    } catch (e) {
                      if (!context.mounted) return;
                      await showErrorDialog(context, ApiClient.humanError(e));
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  },
                  child: const Text('Run Validation'),
                ),
              ),
              const SizedBox(height: 16),
              if (_res == null)
                const Text('Belum ada hasil. Klik Run Validation.')
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('STATUS: ${_res!.isValid ? "✅ VALID" : "❌ TIDAK VALID"}',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        Text('Debit PDF: ${_res!.debitPdf}'),
                        Text('Debit Screenshot: ${_res!.debitScreenshot}'),
                        Text('Selisih Debit: ${_res!.debitDiff}'),
                        const Divider(),
                        Text('Tunai PDF: ${_res!.tunaiPdf}'),
                        Text('Tunai Input Net: ${_res!.tunaiInputNet}'),
                        Text('Selisih Tunai: ${_res!.tunaiDiff}'),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
