import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/token_manager.dart';

class UpcomingSession {
  final int id;
  final String title;
  final String? speaker;
  final String? time;
  final String? location;
  final String? type;
  final String? startTime;
  final String? endTime;

  UpcomingSession({
    required this.id,
    required this.title,
    this.speaker,
    this.time,
    this.location,
    this.type,
    this.startTime,
    this.endTime,
  });

  factory UpcomingSession.fromJson(Map<String, dynamic> j) {
    if (kDebugMode) {
      print('UpcomingSession.fromJson: Parsing $j');
    }
    return UpcomingSession(
      id: j['id'] is int ? j['id'] : int.tryParse('${j['id']}') ?? 0,
      title: (j['title'] ?? j['session_title'] ?? 'Untitled Session').toString(),
      speaker: j['speaker']?.toString() ?? j['speaker_name']?.toString(),
      time: j['time']?.toString(),
      location: j['location']?.toString() ?? j['venue']?.toString(),
      type: j['type']?.toString() ?? j['session_type']?.toString(),
      startTime: j['start_time']?.toString() ?? j['startTime']?.toString(),
      endTime: j['end_time']?.toString() ?? j['endTime']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'speaker': speaker,
    'time': time,
    'location': location,
    'type': type,
    'start_time': startTime,
    'end_time': endTime,
  };
}

class UpcomingSessionsService {
  static List<UpcomingSession>? _mem;
  static final Uri _endpoint = Uri.parse('https://btm.bcommz.com/api/agendas/upcoming');

  static Future<List<UpcomingSession>> fetchUpcomingSessions({bool forceRefresh = false}) async {
    if (!forceRefresh && _mem != null) return _mem!;

    // Get auth token
    final token = await TokenManager.getToken();
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };

    final res = await http.get(_endpoint, headers: headers).timeout(const Duration(seconds: 20));
    
    if (kDebugMode) {
      print('UpcomingSessionsService: GET ${_endpoint.toString()} -> ${res.statusCode}');
    }

    if (res.statusCode != 200) {
      throw Exception('Upcoming Sessions API ${res.statusCode}: ${res.body}');
    }

    final decoded = json.decode(res.body);
    
    if (kDebugMode) {
      print('UpcomingSessionsService: Response type: ${decoded.runtimeType}');
      print('UpcomingSessionsService: Response: $decoded');
    }
    
    // Handle different response formats
    List<dynamic> list = [];
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map) {
      // Try different possible keys
      if (decoded['data'] != null) {
        if (decoded['data'] is List) {
          list = decoded['data'] as List;
        } else if (decoded['data'] is Map) {
          // Single session object - wrap it in a list
          if (decoded['data']['sessions'] != null) {
            list = decoded['data']['sessions'] as List;
          } else {
            // It's a single session object, wrap it in a list
            list = [decoded['data']];
          }
        }
      } else if (decoded['sessions'] != null) {
        list = decoded['sessions'] as List;
      } else if (decoded['upcoming'] != null) {
        list = decoded['upcoming'] as List;
      }
    }
    
    if (kDebugMode) {
      print('UpcomingSessionsService: Extracted list with ${list.length} items');
    }
    
    final items = list.map((e) => UpcomingSession.fromJson(e as Map<String, dynamic>)).toList();

    _mem = items;

    if (kDebugMode) {
      print('UpcomingSessionsService: loaded ${items.length} upcoming sessions');
    }
    return items;
  }

  static Future<void> clearCache() async {
    _mem = null;
  }
}
