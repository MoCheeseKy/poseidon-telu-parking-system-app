import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalCacheStorage {
  static const String buildingsCacheKey = 'poseidon_cache_buildings_v1';
  static const String parkingsCacheKey = 'poseidon_cache_parkings_v1';
  static const String profileCacheKey = 'poseidon_cache_profile_v1';
  static const String vehiclesCacheKey = 'poseidon_cache_vehicles_v1';
  static const String favoriteIdsCacheKey = 'poseidon_cache_favorite_ids_v1';
  static const String notificationPrefsCacheKey =
      'poseidon_cache_notification_prefs_v1';
  static const String reportsCacheKey = 'poseidon_cache_reports_v1';
  static const String notificationsCacheKey = 'poseidon_cache_notifications_v1';
  static const String analyticsCachePrefix = 'poseidon_cache_analytics_v1_';

  static final LocalCacheStorage instance = LocalCacheStorage();

  final Map<String, Object> _memoryFallback = {};

  Future<void> writeJsonList(
    String key,
    List<Map<String, dynamic>> items,
  ) async {
    final encoded = jsonEncode(items);
    _memoryFallback[key] = encoded;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, encoded);
    } catch (_) {
      // Ignore SharedPreferences errors in headless test environments
    }
  }

  Future<List<Map<String, dynamic>>?> readJsonList(String key) async {
    final raw = await _readString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.whereType<Map<String, dynamic>>().toList();
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeJsonMap(String key, Map<String, dynamic> map) async {
    final encoded = jsonEncode(map);
    _memoryFallback[key] = encoded;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, encoded);
    } catch (_) {
      // Ignore SharedPreferences errors in headless test environments
    }
  }

  Future<Map<String, dynamic>?> readJsonMap(String key) async {
    final raw = await _readString(key);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeStringList(String key, List<String> items) async {
    final copy = List<String>.from(items);
    _memoryFallback[key] = copy;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(key, copy);
    } catch (_) {
      // Ignore
    }
  }

  Future<List<String>?> readStringList(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(key);
      if (stored != null) {
        _memoryFallback[key] = stored;
        return List<String>.from(stored);
      }
    } catch (_) {
      // Fallback below
    }
    final mem = _memoryFallback[key];
    return mem is List<String> ? List<String>.from(mem) : null;
  }

  Future<String?> _readString(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(key);
      if (stored != null) {
        _memoryFallback[key] = stored;
        return stored;
      }
    } catch (_) {
      // Fallback below
    }
    final mem = _memoryFallback[key];
    return mem is String ? mem : null;
  }
}
