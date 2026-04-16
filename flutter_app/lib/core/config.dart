class AppConfig {
  // Ganti sesuai IP LAN kamu kalau test di HP (Android).
  // Untuk Windows emulator/desktop: http://127.0.0.1:8000
  // Untuk Android device: http://<IP-PC>:8000
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );
}
