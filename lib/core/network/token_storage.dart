import 'package:shared_preferences/shared_preferences.dart';

/// Persists the JWT locally so the user stays logged in across app restarts.
///
/// Interview note: SharedPreferences is plaintext and fine for a demo.
/// For production, swap this for `flutter_secure_storage`, which encrypts
/// values via Keychain (iOS) / Keystore (Android) — the interface below
/// wouldn't need to change, only this implementation.
class TokenStorage {
  static const _tokenKey = 'auth_token';

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
