import 'package:flutter/material.dart';

class ManualCorrectionScreen extends StatefulWidget {
  final int sessionId;
  const ManualCorrectionScreen({super.key, required this.sessionId});

  @override
  State<ManualCorrectionScreen> createState() => _ManualCorrectionScreenState();
}

class _ManualCorrectionScreenState extends State<ManualCorrectionScreen> {
  // MVP UI: input manual totals. Untuk persist ke backend, perlu endpoint override.
  final _tunai = TextEditingController();
  final _debit = TextEditingController();
  final _kredit = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manual Correction (MVP)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              'Jika OCR/PDF gagal, isi total manual di sini.\n'
              'Catatan: Persist ke server butuh endpoint override (kalau backend kamu belum punya).',
            ),
            const SizedBox(height: 16),
            TextField(controller: _tunai, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Tunai (PDF)')),
            const SizedBox(height: 12),
            TextField(controller: _debit, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Debit (PDF)')),
            const SizedBox(height: 12),
            TextField(controller: _kredit, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Kredit (PDF)')),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  // MVP: hanya UI.
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Tersimpan (UI MVP). Tambahkan endpoint override untuk simpan ke server.')),
                  );
                },
                child: const Text('Simpan'),
              ),
            )
          ],
        ),
      ),
    );
  }
}
