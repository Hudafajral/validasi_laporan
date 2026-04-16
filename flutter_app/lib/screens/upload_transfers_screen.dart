import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/widgets.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import '../state/auth_provider.dart';

class UploadTransfersScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const UploadTransfersScreen({super.key, required this.sessionId});

  @override
  ConsumerState<UploadTransfersScreen> createState() => _UploadTransfersScreenState();
}

class _UploadTransfersScreenState extends ConsumerState<UploadTransfersScreen> {
  bool _loading = false;
  List<String> _paths = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Transfer Images')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final res = await FilePicker.platform.pickFiles(
                    allowMultiple: true,
                    type: FileType.image,
                  );
                  if (res != null) {
                    final p = res.files.where((f) => f.path != null).map((f) => f.path!).toList();
                    setState(() => _paths = p);
                  }
                },
                icon: const Icon(Icons.image),
                label: const Text('Pilih gambar (multi)'),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: _paths.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: const Icon(Icons.image_outlined),
                    title: Text(_paths[i].split(Platform.pathSeparator).last),
                    subtitle: Text(_paths[i]),
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _paths.isEmpty
                      ? null
                      : () async {
                          setState(() => _loading = true);
                          try {
                            final token = ref.read(authProvider).token;
                            final svc = SessionService(ApiClient(token: token));
                            await svc.uploadTransfers(widget.sessionId, _paths.map((p) => File(p)).toList());
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transfers uploaded')));
                            Navigator.of(context).pop();
                          } catch (e) {
                            if (!context.mounted) return;
                            await showErrorDialog(context, ApiClient.humanError(e));
                          } finally {
                            if (mounted) setState(() => _loading = false);
                          }
                        },
                  child: const Text('Upload'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
