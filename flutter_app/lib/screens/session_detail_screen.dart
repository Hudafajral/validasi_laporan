import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/api_client.dart';
import '../services/session_service.dart';
import '../state/auth_provider.dart';
import '../core/widgets.dart';

class SessionDetailScreen extends ConsumerStatefulWidget {
  final int sessionId;
  const SessionDetailScreen({super.key, required this.sessionId});

  @override
  ConsumerState<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends ConsumerState<SessionDetailScreen> {
  bool _loading = true;
  Map<String, dynamic>? _data;
  String? _err;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final token = ref.read(authProvider).token;
      final svc = SessionService(ApiClient(token: token));
      final d = await svc.getSession(widget.sessionId);
      setState(() => _data = d);
    } catch (e) {
      setState(() => _err = ApiClient.humanError(e));
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Session #${widget.sessionId}'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _loading,
        child: _err != null
            ? Center(child: Text(_err!))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: ListTile(
                      title: const Text('Upload PDF laporan'),
                      subtitle: const Text('Ambil total tunai/debit/kredit + tabel kredit'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/upload-pdf'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('Upload screenshot transfer (multi)'),
                      subtitle: const Text('OCR nominal dari bukti transfer'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/upload-transfers'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('Input cash IN/OUT'),
                      subtitle: const Text('Hitung tunai_input_net'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/cash'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('Run Validation + Hasil'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/validate'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('Kredit per tanggal'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/credits'),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      title: const Text('Manual Correction (OCR/PDF gagal)'),
                      subtitle: const Text('MVP: edit manual total (untuk koreksi)'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/sessions/${widget.sessionId}/manual-correction'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_data != null) Text('Raw session data:\n$_data'),
                ],
              ),
      ),
    );
  }
}
