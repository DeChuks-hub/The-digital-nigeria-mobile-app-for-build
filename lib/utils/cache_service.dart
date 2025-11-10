import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple namespaced cache built on SharedPreferences.
/// Supports both (group,key) and single-key helpers so your older calls still work.
class CacheService {
  static String _k(String group, String key) => '$group::$key';

  /// Save any JSON-encodable value with (group,key)
  static Future<void> setJson(String group, String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_k(group, key), jsonEncode(value));
  }

  /// Read a JSON value saved with (group,key). Returns T? (decoded type).
  static Future<T?> getJson<T>(String group, String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_k(group, key));
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded as T;
  }

  /// Remove a single (group,key) item
  static Future<void> remove(String group, String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_k(group, key));
  }

  /// Clear everything under a group (any key that starts with "group::")
  static Future<void> clearGroup(String group) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith('$group::')).toList();
    for (final k in keys) {
      await prefs.remove(k);
    }
  }

  // ---- Single-key convenience (for your _CachingOverlay calls) ----

  /// Save any JSON-encodable value under a single key
  static Future<void> saveJson(String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(value));
  }

  /// Read JSON by single key
  static Future<T?> readJson<T>(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    return decoded as T;
  }

  /// Save a simple string under a single key
  static Future<void> saveString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  /// Read a simple string by single key
  static Future<String?> readString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  /// Remove a single-key item
  static Future<void> removeKey(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }
}
