import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000';
    }

    // Android emulator accesses the host computer through this address.
    return 'http://10.0.2.2:8000';
  }

  static Future<Map<String, dynamic>> runResearch({
    required String query,
    required String reportStyle,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/research/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'query': query,
        'report_style': reportStyle,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Research failed: ${response.body}');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<List<dynamic>> getHistory() async {
    final response = await http.get(
      Uri.parse('$baseUrl/history/?limit=10&offset=0'),
    );

    if (response.statusCode != 200) {
      throw Exception('Unable to load research history');
    }

    final data = jsonDecode(response.body);
    return data['items'] as List<dynamic>;
  }
}
