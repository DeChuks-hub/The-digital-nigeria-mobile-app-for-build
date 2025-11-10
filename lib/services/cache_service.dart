// services/cache_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple namespaced cache on top of SharedPreferences.
/// Keys are stored as  "<group>:<key>"
class CacheService {
  static String _k(String group, String key) => '$group:$key';

  /// Save any JSON-encodable value under a namespaced key.
  static Future<void> setJson(String group, String key, Object? value) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(value);
    await prefs.setString(_k(group, key), jsonStr);
  }

  /// Read a previously saved JSON value.
  /// Callers should cast to the expected shape, e.g.:
  /// final list = await CacheService.getJson<List>('agenda','list');
  static Future<T?> getJson<T>(String group, String key) async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_k(group, key));
    if (str == null) return null;
    final decoded = jsonDecode(str);
    return decoded as T?;
  }

  /// Convenience: save JSON without an explicit group (defaults to "app").
  /// You used this in the caching overlay: CacheService.saveJson('cached_agendas', agendas)
  static Future<void> saveJson(String key, Object? value, {String group = 'app'}) {
    return setJson(group, key, value);
  }

  /// Convenience: read JSON without an explicit group (defaults to "app").
  static Future<T?> readJson<T>(String key, {String group = 'app'}) {
    return getJson<T>(group, key);
  }

  /// Save a plain string value.
  static Future<void> saveString(String group, String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_k(group, key), value);
  }

  static Future<String?> getString(String group, String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_k(group, key));
  }

  /// Remove one key in a group.
  static Future<void> remove(String group, String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_k(group, key));
  }

  /// Clear all keys that belong to a group.
  static Future<void> clearGroup(String group) async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys();
    final prefix = '$group:';
    final futures = <Future<bool>>[];
    for (final k in keys) {
      if (k.startsWith(prefix)) {
        futures.add(prefs.remove(k));
      }
    }
    await Future.wait(futures);
  }
}
