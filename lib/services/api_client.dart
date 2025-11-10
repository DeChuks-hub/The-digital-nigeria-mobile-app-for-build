import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/token_manager.dart';

class ApiClient {
  ApiClient({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Change this to your API base
  static const String baseUrl = 'https://btm.bcommz.com';

  /// Common headers (adds Bearer if token present)
  static Future<Map<String, String>> _headers() async {
    final token = await TokenManager.getToken();
    final h = <String, String>{
      'Accept': 'application/json',
      // If your API needs JSON posts:
      // 'Content-Type': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  /// Helper to mask long tokens in logs
  String _mask(String? token) {
    if (token == null || token.length < 12) return '***';
    return '${token.substring(0, 6)}...${token.substring(token.length - 6)}';
  }

  /// GET with **full verbose logs** and **no auto-redirects** (to detect login redirects)
  Future<http.Response> getVerbose(String path,
      {Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final token = await TokenManager.getToken();
    final headers = await _headers();

    if (kDebugMode) {
      debugPrint('┌──── GET $uri');
      debugPrint('│ Headers: ${{
        ...headers,
        if (headers.containsKey('Authorization'))
          'Authorization': 'Bearer ${_mask(token)}'
      }}');
    }

    // Use Request to control followRedirects
    final request = http.Request('GET', uri)
      ..headers.addAll(headers)
      ..followRedirects = false
      ..persistentConnection = true;

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (kDebugMode) {
      debugPrint('│ Status: ${response.statusCode}');
      // show where it tried to redirect to (common on 302→/login)
      if (response.isRedirect || response.statusCode == 302 || response.statusCode == 301) {
        debugPrint('│ Redirect → ${response.headers['location']}');
      }

      // Try to pretty print JSON, otherwise raw text
      String bodyPreview;
      try {
        final j = json.decode(response.body);
        bodyPreview = const JsonEncoder.withIndent('  ').convert(j);
      } catch (_) {
        bodyPreview = response.body;
      }
      debugPrint('│ Body:\n$bodyPreview');
      debugPrint('└──────────────────────────');
    }
    return response;
  }
}
