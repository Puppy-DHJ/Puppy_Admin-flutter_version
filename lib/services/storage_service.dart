import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _kHost = 'api_host';
  static const String _kToken = 'auth_token';
  static const String _kUser = 'auth_user';

  static const String defaultHost = 'http://127.0.0.1:8080';

  static Future<SharedPreferences> get _prefs async =>
      SharedPreferences.getInstance();

  // ---------- Host ----------
  static Future<String> getHost() async {
    final h = (await _prefs).getString(_kHost);
    if (h == null || h.trim().isEmpty) return defaultHost;
    return h.trim();
  }

  static Future<void> setHost(String host) async {
    final h = host.trim();
    await (await _prefs).setString(_kHost, h.isEmpty ? defaultHost : h);
  }

  // ---------- Auth ----------
  static Future<String?> getToken() async =>
      (await _prefs).getString(_kToken);

  static Future<bool> isLoggedIn() async {
    final t = await getToken();
    return t != null && t.isNotEmpty;
  }

  static Future<void> saveSession({
    required String token,
    Map<String, dynamic>? user,
  }) async {
    final p = await _prefs;
    await p.setString(_kToken, token);
    if (user != null) {
      await p.setString(_kUser, jsonEncode(user));
    }
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final raw = (await _prefs).getString(_kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearAuth() async {
    final p = await _prefs;
    await p.remove(_kToken);
    await p.remove(_kUser);
  }
}
