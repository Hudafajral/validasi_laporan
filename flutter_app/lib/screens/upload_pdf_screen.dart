import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/widgets.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import '../state/auth_provider.dart';

class UploadPdfScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const UploadPdfScreen({super.key, required this.sessionId});

  @override
  ConsumerState<UploadPdfScreen> createState() => _UploadPdfScreenState();
}

class _UploadPdfScreenState extends ConsumerState<UploadPdfScreen> {
  bool _loading = false;
  String? _pickedPath;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload PDF')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              OutlinedButton.icon(
                onPressed: () async {
                  final res = await FilePicker.platform.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['pdf'],
                  );
                  if (res != null && res.files.single.path != null) {
                    setState(() => _pickedPath = res.files.single.path);
                  }
                },
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Pilih PDF'),
              ),
              const SizedBox(height: 12),
              if (_pickedPath != null) Text('File: $_pickedPath'),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _pickedPath == null
                      ? null
                      : () async {
                          setState(() => _loading = true);
                          try {
                            final token = ref.read(authProvider).token;
                            final svc = SessionService(ApiClient(token: token));
                            await svc.uploadPdf(widget.sessionId, File(_pickedPath!));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PDF uploaded')));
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
