import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const String _tokenKey = 'poseidon_jwt_access_token';
  final FlutterSecureStorage _storage;
  String? _memoryFallback;

  TokenStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<String?> getToken() async {
    try {
      final value = await _storage.read(key: _tokenKey);
      if (value != null && value.isNotEmpty) {
        _memoryFallback = value;
        return value;
      }
    } on MissingPluginException {
      // Fall back to SharedPreferences / memory below
    } on PlatformException {
      // Fall back to SharedPreferences / memory below
    } catch (_) {
      // Fall back below
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final fallback = prefs.getString(_tokenKey);
      if (fallback != null && fallback.isNotEmpty) {
        _memoryFallback = fallback;
        return fallback;
      }
    } catch (_) {
      // Ignore in test environments
    }

    return _memoryFallback;
  }

  Future<void> saveToken(String token) async {
    _memoryFallback = token;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } on MissingPluginException {
      // Fall back to SharedPreferences below
    } on PlatformException {
      // Fall back to SharedPreferences below
    } catch (_) {
      // Ignore
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (_) {
      // Ignore in unit/widget tests
    }
  }

  Future<void> clearToken() async {
    _memoryFallback = null;
    try {
      await _storage.delete(key: _tokenKey);
    } on MissingPluginException {
      // Ignore
    } on PlatformException {
      // Ignore
    } catch (_) {
      // Ignore
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {
      // Ignore in unit/widget tests
    }
  }
}
