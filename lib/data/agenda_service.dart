import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'agenda_models.dart';
import '../services/cache_service.dart';
import '../utils/token_manager.dart';

class AgendaService {
  static List<Agenda>? _mem;

  static final Uri _endpoint = Uri.parse('https://btm.bcommz.com/api/agendas');

  /// Call this at login to fetch once and seed disk + memory cache
  static Future<void> preloadAfterLogin() async {
    await fetchAgendas(forceRefresh: true);
  }

  /// Main fetch. Reads memory → disk → network (if force or empty)
  static Future<List<Agenda>> fetchAgendas({bool forceRefresh = false}) async {
    // memory
    if (!forceRefresh && _mem != null) return _mem!;

    // disk
    if (!forceRefresh) {
      final cached = await CacheService.getJson<List>('agenda', 'list');
      if (cached != null) {
        final agendas = cached
            .map((e) => Agenda.fromJson(e as Map<String, dynamic>))
            .toList();
        _mem = agendas;
        return agendas;
      }
    }

    // network
    // Get auth token
    final token = await TokenManager.getToken();
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final res = await http.get(_endpoint, headers: headers).timeout(const Duration(seconds: 20));
    if (res.statusCode != 200) {
      throw Exception('Agenda API ${res.statusCode}: ${res.body}');
    }

    final decoded = jsonDecode(res.body);
    final list = (decoded is List) ? decoded : (decoded['data'] as List? ?? []);
    final agendas = list
        .map((e) => Agenda.fromJson(e as Map<String, dynamic>))
        .toList();

    // sort
    agendas.sort((a, b) {
      final ad = _safeDay(a.date);
      final bd = _safeDay(b.date);
      final c = ad.compareTo(bd);
      if (c != 0) return c;
      return (a.startTime ?? '').compareTo(b.startTime ?? '');
    });

    // save to caches
    _mem = agendas;
    await CacheService.setJson(
      'agenda',
      'list',
      agendas.map((e) => e.toJson()).toList(),
    );

    if (kDebugMode) {
      print('AgendaService: cached ${agendas.length} agenda items');
    }
    return agendas;
  }

  /// Clear caches when user logs out
  static Future<void> clearCache() async {
    _mem = null;
    await CacheService.clearGroup('agenda');
  }

  // helpers
  static DateTime _safeDay(String? ymd) {
    final d = _parseDateYMD(ymd) ?? DateTime(1970, 1, 1);
    return DateTime(d.year, d.month, d.day);
  }

  static DateTime? _parseDateYMD(String? ymd) {
    if (ymd == null) return null;
    try {
      final p = ymd.split('-');
      if (p.length != 3) return null;
      return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
    } catch (_) {
      return null;
    }
  }
}
