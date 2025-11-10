import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/cache_service.dart';
import '../utils/token_manager.dart';

// Replace with your real model if you have one.
class Speaker {
  final int id;
  final String name;
  final String? title;
  final String? org;
  final String? photo;

  Speaker({required this.id, required this.name, this.title, this.org, this.photo});

  factory Speaker.fromJson(Map<String, dynamic> j) => Speaker(
    id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
    name: j['name'] ?? '',
    title: j['title'],
    org: j['org'],
    photo: j['photo'],
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'title': title, 'org': org, 'photo': photo,
  };
}

class SpeakersService {
  static List<Speaker>? _mem;

  // Change to your real API
  static final Uri _endpoint = Uri.parse('https://btm.bcommz.com/api/v1/speakers');

  static Future<void> preloadAfterLogin() async {
    await fetchSpeakers(forceRefresh: true);
  }

  static Future<List<Speaker>> fetchSpeakers({bool forceRefresh = false}) async {
    if (!forceRefresh && _mem != null) return _mem!;

    if (!forceRefresh) {
      final cached = await CacheService.getJson<List>('speakers', 'list');
      if (cached != null) {
        final items = cached.map((e) => Speaker.fromJson(e as Map<String, dynamic>)).toList();
        _mem = items;
        return items;
      }
    }

    // Get auth token
    final token = await TokenManager.getToken();
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final res = await http.get(_endpoint, headers: headers).timeout(const Duration(seconds: 20));
    if (kDebugMode) {
      print('SpeakersService: GET ${_endpoint.toString()} -> ${res.statusCode}');
      print('SpeakersService: Response body (truncated 1024): ${res.body.length > 1024 ? res.body.substring(0, 1024) + "..." : res.body}');
    }

    if (res.statusCode != 200) {
      throw Exception('Speakers API ${res.statusCode}: ${res.body}');
    }

    final decoded = json.decode(res.body);
    // Robust extraction: support various possible JSON shapes
    List<dynamic> list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic>) {
      if (decoded['data'] is List) {
        list = decoded['data'] as List<dynamic>;
      } else if (decoded['speakers'] is List) {
        list = decoded['speakers'] as List<dynamic>;
      } else if (decoded.values.any((v) => v is List)) {
        // pick first list value
        list = decoded.values.firstWhere((v) => v is List) as List<dynamic>;
      } else {
        list = <dynamic>[];
      }
    } else {
      list = <dynamic>[];
    }

    final items = list.map((e) => Speaker.fromJson(e as Map<String, dynamic>)).toList();

    _mem = items;
    await CacheService.setJson('speakers', 'list', items.map((e) => e.toJson()).toList());

    if (kDebugMode) {
      print('SpeakersService: cached ${items.length} speakers');
    }
    return items;
  }

  static Future<void> clearCache() async {
    _mem = null;
    await CacheService.clearGroup('speakers');
  }
}
