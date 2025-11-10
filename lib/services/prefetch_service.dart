// services/prefetch_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/speaker.dart';

import '../utils/token_manager.dart';

class PrefetchService {
  static const String _base = 'https://btm.bcommz.com/api';

  // Only include headers that matter for auth'd GETs.
  static Map<String, String> _headers(String token) => {
    'Authorization': 'Bearer $token',
    'Accept': 'application/json',
  };

  // Pull token or throw with a descriptive message
  static Future<String> _getTokenOrThrow() async {
    final token = await TokenManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('No auth token found. Did you call TokenManager.saveToken(...) after login?');
    }
    return token;
  }

  // Send a request without following redirects so we can detect login redirects
  static Future<http.Response> _sendNoRedirect(http.BaseRequest req) async {
    final client = http.Client();
    try {
      // do NOT mutate req after this point except followRedirects
      req.followRedirects = false;
      final streamed = await client.send(req);
      return await http.Response.fromStream(streamed);
    } finally {
      client.close();
    }
  }

  static List<dynamic> _parseListOrData(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map && decoded['data'] is List) return decoded['data'] as List;
    return const [];
  }

  /// Quick auth sanity check. Returns true if a small authorized request succeeds with JSON.
  static Future<bool> ping() async {
    final token = await _getTokenOrThrow();
    final candidates = <String>[
      '$_base/v1/speakers?limit=1',
      '$_base/agendas?limit=1',
    ];

    for (final url in candidates) {
      final req = http.Request('GET', Uri.parse(url))..headers.addAll(_headers(token));
      final res = await _sendNoRedirect(req);

      if (kDebugMode) {
        print('[PING] GET $url  -> ${res.statusCode}');
        final ct = res.headers['content-type'] ?? '';
        if (!ct.contains('application/json')) {
          print('[PING] Non-JSON content-type "$ct" (possible HTML login redirect).');
        }
      }

      if (res.isRedirect) {
        if (kDebugMode) print('[PING] Redirect detected -> likely unauthenticated.');
        continue;
      }
      if (res.statusCode == 200) {
        try {
          final body = json.decode(res.body);
          return body is Map || body is List;
        } catch (_) {
          // Not JSON
        }
      }
    }
    return false;
  }

  static Future<List<dynamic>> fetchSpeakers({required String token}) async {
    final client = http.Client();
    try {
      final uri = Uri.parse('$_base/v1/speakers');
      if (kDebugMode) {
        print('PrefetchService.fetchSpeakers: Calling GET $uri');
        print('PrefetchService.fetchSpeakers: Token: ${token.substring(0, 10)}...');
      }
      final req = http.Request('GET', uri)..headers.addAll(_headers(token));
      final streamed = await client.send(req..followRedirects = false);
      if (streamed.isRedirect) {
        if (kDebugMode) print('PrefetchService.fetchSpeakers: REDIRECT detected (bad/expired token)');
        throw Exception('Redirected to login (bad token)');
      }
      final res = await http.Response.fromStream(streamed);
      if (kDebugMode) {
        print('PrefetchService.fetchSpeakers: Status ${res.statusCode}');
        print('PrefetchService.fetchSpeakers: Body (first 500 chars): ${res.body.length > 500 ? res.body.substring(0, 500) + "..." : res.body}');
      }
      if (res.statusCode != 200) {
        throw Exception('Speakers API ${res.statusCode}: ${res.body}');
      }
      final decoded = json.decode(res.body);
      
      // Robust extraction: support various JSON shapes
      List<dynamic> list;
      if (decoded is List) {
        list = decoded;
      } else if (decoded is Map<String, dynamic>) {
        if (decoded['data'] is List) {
          list = decoded['data'] as List<dynamic>;
        } else if (decoded['speakers'] is List) {
          list = decoded['speakers'] as List<dynamic>;
        } else if (decoded.values.any((v) => v is List)) {
          list = decoded.values.firstWhere((v) => v is List) as List<dynamic>;
        } else {
          list = <dynamic>[];
        }
      } else {
        list = <dynamic>[];
      }
      
      if (kDebugMode) print('PrefetchService.fetchSpeakers: Extracted ${list.length} items from JSON');
      // Return raw JSON list so callers can normalize as needed
      return list.cast<Map<String, dynamic>>();
    } finally {
      client.close();
    }
  }

  /// Fetch agendas. Tries /agendas endpoint.
  static Future<List<dynamic>> fetchAgendas({required String token}) async {
    final token = await _getTokenOrThrow();
    final paths = <String>['/agendas'];

    for (final path in paths) {
      final url = '$_base$path';
      final req = http.Request('GET', Uri.parse(url))..headers.addAll(_headers(token));
      final res = await _sendNoRedirect(req);

      if (kDebugMode) {
        print('[Agendas] GET $url -> ${res.statusCode}');
        print('[Agendas] Headers: ${res.headers}');
        if (res.statusCode >= 400) print('[Agendas] Body: ${res.body}');
      }

      if (res.isRedirect) {
        if (kDebugMode) print('[Agendas] Redirect -> login page (bad/expired token).');
        continue;
      }

      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        return _parseListOrData(decoded);
      }

      if (res.statusCode == 401) {
        continue;
      }
    }

    throw Exception('Agenda fetch failed: Unauthorized (401) or invalid endpoint. '
        'Check token and whether /admin/agendas is the correct route.');
  }
}
