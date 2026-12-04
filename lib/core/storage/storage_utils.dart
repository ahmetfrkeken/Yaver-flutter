import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';

/// Lokal depolama.
/// - Hassas veri (token): flutter_secure_storage (iOS Keychain / Android Keystore)
/// - Geri kalan her şey: SharedPreferences
class StorageUtils {
  StorageUtils._();

  static SharedPreferences? _prefs;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static const String _keyToken = 'user_token';
  static const String _keyRefreshToken = 'user_refresh_token';
  static const String _keyUser = 'user_data';
  static const String _keyLanguageCode = 'language_code';

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    final prefs = _prefs;
    if (prefs == null) {
      throw Exception('StorageUtils has not been initialized. Call init() before using.');
    }
    return prefs;
  }

  // ─────────────────────────────────────────────
  //  Token (güvenli depolama)
  // ─────────────────────────────────────────────

  static Future<void> setToken(String token) => _secureStorage.write(key: _keyToken, value: token);

  static Future<String?> getToken() async {
    try {
      return await _secureStorage.read(key: _keyToken);
    } catch (_) {
      // Keystore bozulmuşsa (ör. yedekten geri yükleme) uygulama çökmesin, tekrar giriş istensin
      await clearToken();
      return null;
    }
  }

  static Future<void> clearToken() => _secureStorage.delete(key: _keyToken);

  static Future<void> setRefreshToken(String token) => _secureStorage.write(key: _keyRefreshToken, value: token);

  static Future<String?> getRefreshToken() async {
    try {
      return await _secureStorage.read(key: _keyRefreshToken);
    } catch (_) {
      await clearRefreshToken();
      return null;
    }
  }

  static Future<void> clearRefreshToken() => _secureStorage.delete(key: _keyRefreshToken);

  // ─────────────────────────────────────────────
  //  User
  // ─────────────────────────────────────────────

  static Future<void> setUser(User user) => _p.setString(_keyUser, jsonEncode(user.toJson()));

  static User? getUser() {
    final userString = _p.getString(_keyUser);
    if (userString == null || userString.isEmpty) return null;
    try {
      return User.fromJson(jsonDecode(userString) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearUser() => _p.remove(_keyUser);

  // ─────────────────────────────────────────────
  //  Dil
  // ─────────────────────────────────────────────

  static Future<void> setLanguageCode(String code) => _p.setString(_keyLanguageCode, code);

  static String? getLanguageCode() => _p.getString(_keyLanguageCode);
}
