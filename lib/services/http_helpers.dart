// lib/services/http_helpers.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../utils/token_manager.dart';

class HttpHelpers {
  static const String base = 'https://btm.bcommz.com';

  static Future<http.Response> getAuth(String path) async {
    final token = await TokenManager.getToken();
    if (kDebugMode) {
      debugPrint('[HTTP] GET $base$path');
      debugPrint('[HTTP] token present? ${token != null}');
    }
    final headers = {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
    final uri = Uri.parse('$base$path');
    final res = await http.get(uri, headers: headers);
    if (kDebugMode) {
      debugPrint('[HTTP] → ${res.statusCode}');
      debugPrint('[HTTP] body (first 300): ${res.body.length > 300 ? res.body.substring(0,300) : res.body}');
    }
    return res;
  }
}
// TODO Implement this library.