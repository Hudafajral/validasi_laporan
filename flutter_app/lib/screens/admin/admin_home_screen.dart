import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('User Management'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/admin/users'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Settings (tolerance, mode A/B, template JSON)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/admin/settings'),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('Audit Logs'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/admin/audit'),
            ),
          ),
        ],
      ),
    );
  }
}
