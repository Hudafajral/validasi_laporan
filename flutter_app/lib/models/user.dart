class User {
  final int id;
  final String email;
  final String role;
  final bool isActive;

  User({required this.id, required this.email, required this.role, required this.isActive});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'],
        email: j['email'] ?? j['username'] ?? '',
        role: j['role'] ?? 'USER',
        isActive: j['is_active'] ?? true,
      );
}
