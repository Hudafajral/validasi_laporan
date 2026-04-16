import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/widgets.dart';
import '../../services/api_client.dart';
import '../../state/admin_provider.dart';

class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String _role = 'USER';
  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    final admin = ref.read(adminServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: LoadingOverlay(
        isLoading: _loading,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email/Username')),
              const SizedBox(height: 12),
              TextField(controller: _pass, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
              const SizedBox(height: 12),
              DropdownButtonFormField(
                value: _role,
                items: const [
                  DropdownMenuItem(value: 'USER', child: Text('USER')),
                  DropdownMenuItem(value: 'ADMIN', child: Text('ADMIN')),
                ],
                onChanged: (v) => setState(() => _role = v?.toString() ?? 'USER'),
                decoration: const InputDecoration(labelText: 'Role'),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    setState(() => _loading = true);
                    try {
                      final u = await admin.createUser(email: _email.text.trim(), password: _pass.text.trim(), role: _role);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Created user: ${u.email}')));
                      _email.clear();
                      _pass.clear();
                    } catch (e) {
                      if (!context.mounted) return;
                      await showErrorDialog(context, ApiClient.humanError(e));
                    } finally {
                      if (mounted) setState(() => _loading = false);
                    }
                  },
                  child: const Text('Create User'),
                ),
              ),
              const SizedBox(height: 16),
              const Text('Disable/reset password UI bisa ditambahkan list users.\n(MVP: create user dulu)'),
            ],
          ),
        ),
      ),
    );
  }
}
