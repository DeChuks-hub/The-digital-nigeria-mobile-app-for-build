import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/cache_service.dart';
import '../utils/token_manager.dart';

class LiveFeed {
  final int id;
  final String title;
  final String? content;
  final String? image;
  final String? author;
  final String? createdAt;
  final String? category;

  LiveFeed({
    required this.id,
    required this.title,
    this.content,
    this.image,
    this.author,
    this.createdAt,
    this.category,
  });

  factory LiveFeed.fromJson(Map<String, dynamic> j) {
    String? imageUrl;
    final image = j['image'] ?? j['photo'] ?? j['media'];
    if (image is Map) {
      imageUrl = (image['original_url'] ??
          image['url'] ??
          image['preview'] ??
          image['thumbnail'] ??
          '')
          .toString();
    } else if (image is String) {
      imageUrl = image;
    }

    return LiveFeed(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      title: (j['title'] ?? '').toString(),
      content: j['content']?.toString() ?? j['description']?.toString(),
      image: imageUrl,
      author: j['author']?.toString() ?? j['user']?.toString(),
      createdAt: j['created_at']?.toString() ?? j['timestamp']?.toString(),
      category: j['category']?.toString() ?? j['type']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'image': image,
    'author': author,
    'created_at': createdAt,
    'category': category,
  };
}

class LiveFeedsService {
  static List<LiveFeed>? _mem;
  static final Uri _endpoint = Uri.parse('https://btm.bcommz.com/api/v1/live-feeds');

  static Future<void> preloadAfterLogin() async {
    await fetchLiveFeeds(forceRefresh: true);
  }

  static Future<List<LiveFeed>> fetchLiveFeeds({bool forceRefresh = false}) async {
    if (!forceRefresh && _mem != null) return _mem!;

    if (!forceRefresh) {
      final cached = await CacheService.getJson<List>('live_feeds', 'list');
      if (cached != null) {
        final items = cached.map((e) => LiveFeed.fromJson(e as Map<String, dynamic>)).toList();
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
      print('LiveFeedsService: GET ${_endpoint.toString()} -> ${res.statusCode}');
    }

    if (res.statusCode != 200) {
      throw Exception('Live Feeds API ${res.statusCode}: ${res.body}');
    }

    final decoded = json.decode(res.body);
    final list = (decoded is List) ? decoded : (decoded['data'] as List? ?? []);
    final items = list.map((e) => LiveFeed.fromJson(e as Map<String, dynamic>)).toList();

    // Sort by created_at (newest first)
    items.sort((a, b) {
      if (a.createdAt == null || b.createdAt == null) return 0;
      return b.createdAt!.compareTo(a.createdAt!);
    });

    _mem = items;
    await CacheService.setJson('live_feeds', 'list', items.map((e) => e.toJson()).toList());

    if (kDebugMode) {
      print('LiveFeedsService: cached ${items.length} live feeds');
    }
    return items;
  }

  static Future<void> clearCache() async {
    _mem = null;
    await CacheService.clearGroup('live_feeds');
  }
}
