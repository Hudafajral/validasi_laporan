import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets.dart';
import '../../models/admin.dart';
import '../../services/api_client.dart';
import '../../state/admin_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _tolerance = TextEditingController();
  final _template = TextEditingController();
  String _mode = 'A';
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: async.when(
        data: (s) => LoadingOverlay(
          isLoading: _saving,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              children: [
                Text('Tolerance saat ini: ${s.tolerance}'),
                const SizedBox(height: 8),
                TextField(
                  controller: _tolerance..text = _tolerance.text.isEmpty ? s.tolerance.toString() : _tolerance.text,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tolerance (integer)'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: _mode,
                  items: const [
                    DropdownMenuItem(value: 'A', child: Text('Mode A (pelunasan tidak ubah validasi harian)')),
                    DropdownMenuItem(value: 'B', child: Text('Mode B')),
                  ],
                  onChanged: (v) => setState(() => _mode = v ?? 'A'),
                  decoration: const InputDecoration(labelText: 'Payment Mode'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _template..text = _template.text.isEmpty ? s.pdfTemplateJson : _template.text,
                  maxLines: 10,
                  decoration: const InputDecoration(labelText: 'PDF Template JSON'),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      setState(() => _saving = true);
                      try {
                        final admin = ref.read(adminServiceProvider);
                        final next = AppSettings(
                          tolerance: int.tryParse(_tolerance.text.trim()) ?? s.tolerance,
                          paymentMode: _mode,
                          pdfTemplateJson: _template.text,
                        );
                        await admin.updateSettings(next);
                        ref.invalidate(settingsProvider);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings updated')));
                      } catch (e) {
                        if (!context.mounted) return;
                        await showErrorDialog(context, ApiClient.humanError(e));
                      } finally {
                        if (mounted) setState(() => _saving = false);
                      }
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
