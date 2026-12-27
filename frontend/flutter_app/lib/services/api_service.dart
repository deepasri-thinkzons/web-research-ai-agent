import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

class HistoryPageData {
  final List<dynamic> items;
  final int limit;
  final int offset;
  final int total;

  const HistoryPageData({
    required this.items,
    required this.limit,
    required this.offset,
    required this.total,
  });
}

class ApiService {
  static Map<String, String> get _authHeaders {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    return token == null ? {} : {'Authorization': 'Bearer $token'};
  }

  static String get baseUrl {
    if (kIsWeb) {
      return 'https://web-research-ai-agent-api.onrender.com';
    }

    // Android emulator accesses the host computer through this address.
    return 'https://web-research-ai-agent-api.onrender.com';
  }

  static Future<Map<String, dynamic>> runResearch({
    required String query,
    required String reportStyle,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/research/'),
      headers: {'Content-Type': 'application/json', ..._authHeaders},
      body: jsonEncode({'query': query, 'report_style': reportStyle}),
    );

    if (response.statusCode != 200) {
      throw Exception('Research failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<HistoryPageData> getHistory({
    int limit = 5,
    int offset = 0,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/history/?limit=$limit&offset=$offset'),
      headers: _authHeaders,
    );

    if (response.statusCode != 200) {
      throw Exception('Unable to load research history');
    }

    final data = jsonDecode(response.body);
    if (data is Map && data['items'] is List) {
      return HistoryPageData(
        items: (data['items'] as List).cast<dynamic>(),
        limit: (data['limit'] as num?)?.toInt() ?? limit,
        offset: (data['offset'] as num?)?.toInt() ?? offset,
        total: (data['total'] as num?)?.toInt() ?? 0,
      );
    }
    throw const FormatException('History response did not contain items.');
  }

  static Future<HistoryPageData> getExplore({
    int limit = 50,
    int offset = 0,
  }) async {
    final response = await http.get(
      Uri.parse('$baseUrl/history/explore?limit=$limit&offset=$offset'),
    );
    if (response.statusCode != 200) {
      throw Exception('Unable to load community research');
    }
    final data = jsonDecode(response.body);
    if (data is Map && data['items'] is List) {
      final items = (data['items'] as List).cast<dynamic>();
      return HistoryPageData(
        items: items,
        limit: limit,
        offset: offset,
        total: (data['total'] as num?)?.toInt() ?? items.length,
      );
    }
    throw const FormatException('Explore response did not contain items.');
  }

  static Future<void> setResearchPublished({
    required String id,
    required bool isPublic,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/history/$id/visibility'),
      headers: {'Content-Type': 'application/json', ..._authHeaders},
      body: jsonEncode({'is_public': isPublic}),
    );
    if (response.statusCode != 200) {
      throw Exception('Unable to update report sharing: ${response.body}');
    }
  }
}
