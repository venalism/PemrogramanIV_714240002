import 'package:shared_preferences/shared_preferences.dart';

class AuthManager {
  static const duration = Duration(hours: 4);
  final String username;
  final String token;
  final DateTime expiresAt;
  const AuthManager._(this.username, this.token, this.expiresAt);

  static Future<AuthManager?> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final time = DateTime.tryParse(prefs.getString('loginTime') ?? '');
    final username = prefs.getString('username') ?? '';
    final token = prefs.getString('token') ?? '';
    final now = DateTime.now();
    if (prefs.getBool('loginStatus') == true &&
        time != null &&
        !time.isAfter(now) &&
        now.difference(time) < duration &&
        username.isNotEmpty &&
        token.isNotEmpty) {
      return AuthManager._(username, token, time.add(duration));
    }
    await logout();
    return null;
  }

  static Future<AuthManager> login(String username, String token) async {
    final prefs = await SharedPreferences.getInstance();
    final time = DateTime.now().toUtc();
    try {
      await prefs.setString('username', username);
      await prefs.setString('token', token);
      await prefs.setString('loginTime', time.toIso8601String());
      await prefs.setBool('loginStatus', true);
      return AuthManager._(username, token, time.add(duration));
    } catch (_) {
      await logout();
      rethrow;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait(
      ['loginStatus', 'token', 'username', 'loginTime'].map(prefs.remove),
    );
  }
}
