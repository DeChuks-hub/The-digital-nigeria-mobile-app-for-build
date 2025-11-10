// lib/utils/token_manager.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TokenManager {
  static const String _tokenKey    = "auth_token";
  static const String _userIdKey   = "user_id";
  static const String _emailKey    = "user_email";
  static const String _userDataKey = "user_data";

  // --- Write helpers --------------------------------------------------------

  /// Backward-compatible: you can call saveToken(token) OR saveToken(token, userId)
  static Future<void> saveToken(String token, [String? userId]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token.trim());
    if (userId != null && userId.isNotEmpty) {
      await prefs.setString(_userIdKey, userId);
    }
  }

  /// Preferred all-in-one setter (optional fields)
  static Future<void> saveAuth({
    required String token,
    String? userId,
    String? email,
    Map<String, dynamic>? userData,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token.trim());
    if (userId != null) await prefs.setString(_userIdKey, userId);
    if (email  != null) await prefs.setString(_emailKey, email);
    if (userData != null) {
      await prefs.setString(_userDataKey, jsonEncode(userData));
    }
  }

  static Future<void> saveUserData(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    // Convert all values to strings to avoid type errors when reading later
    final sanitizedData = userData.map((key, value) => MapEntry(key, value?.toString() ?? ''));
    await prefs.setString(_userDataKey, jsonEncode(sanitizedData));
  }

  static Future<void> saveEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
  }

  static Future<void> setUserDetails(String name, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("user_name", name);
    await prefs.setString("user_role", role);
  }

  static Future<void> setUserId(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
  }

  /// Clear everything on logout
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userIdKey);
    await prefs.remove(_userDataKey);
    await prefs.remove(_emailKey);
    await prefs.remove("user_name");
    await prefs.remove("user_role");
  }

  // --- Read helpers ---------------------------------------------------------

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final t = prefs.getString(_tokenKey);
    return t?.trim();
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final s = prefs.getString(_userDataKey);
    if (s == null) return null;
    try {
      return jsonDecode(s) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> getUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      "name": prefs.getString("user_name") ?? "Unknown",
      "role": prefs.getString("user_role") ?? "Guest",
    };
  }

  static Future<bool> isLoggedIn() async {
    final t = await getToken();
    return t != null && t.isNotEmpty;
  }

  /// Convenience: build Authorization header
  static Future<Map<String, String>> authHeaders({Map<String, String>? extra}) async {
    final token = await getToken();
    final base = <String, String>{
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    if (extra != null) base.addAll(extra);
    return base;
  }
}
