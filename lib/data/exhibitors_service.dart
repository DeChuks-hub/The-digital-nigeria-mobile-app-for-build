import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/cache_service.dart';
import '../utils/token_manager.dart';

class Exhibitor {
  final int id;
  final String name;
  final String? description;
  final String? logo;
  final String? website;
  final String? booth;

  Exhibitor({
    required this.id,
    required this.name,
    this.description,
    this.logo,
    this.website,
    this.booth,
  });

  factory Exhibitor.fromJson(Map<String, dynamic> j) {
    String? logoUrl;
    final logo = j['logo'];
    if (logo is Map) {
      logoUrl = (logo['original_url'] ??
          logo['url'] ??
          logo['preview'] ??
          logo['thumbnail'] ??
          '')
          .toString();
    } else if (logo is String) {
      logoUrl = logo;
    }

    return Exhibitor(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      name: (j['name'] ?? '').toString(),
      description: j['description']?.toString(),
      logo: logoUrl,
      website: j['website']?.toString(),
      booth: j['booth']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'logo': logo,
    'website': website,
    'booth': booth,
  };
}

class ExhibitorsService {
  static List<Exhibitor>? _mem;
  static final Uri _endpoint = Uri.parse('https://btm.bcommz.com/api/v1/exhibitors');

  static Future<void> preloadAfterLogin() async {
    await fetchExhibitors(forceRefresh: true);
  }

  static Future<List<Exhibitor>> fetchExhibitors({bool forceRefresh = false}) async {
    if (!forceRefresh && _mem != null) return _mem!;

    if (!forceRefresh) {
      final cached = await CacheService.getJson<List>('exhibitors', 'list');
      if (cached != null) {
        final items = cached.map((e) => Exhibitor.fromJson(e as Map<String, dynamic>)).toList();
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
      print('ExhibitorsService: GET ${_endpoint.toString()} -> ${res.statusCode}');
    }

    if (res.statusCode != 200) {
      throw Exception('Exhibitors API ${res.statusCode}: ${res.body}');
    }

    final decoded = json.decode(res.body);
    final list = (decoded is List) ? decoded : (decoded['data'] as List? ?? []);
    final items = list.map((e) => Exhibitor.fromJson(e as Map<String, dynamic>)).toList();

    _mem = items;
    await CacheService.setJson('exhibitors', 'list', items.map((e) => e.toJson()).toList());

    if (kDebugMode) {
      print('ExhibitorsService: cached ${items.length} exhibitors');
    }
    return items;
  }

  static Future<void> clearCache() async {
    _mem = null;
    await CacheService.clearGroup('exhibitors');
  }
}
