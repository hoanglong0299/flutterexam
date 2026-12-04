import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/place.dart';

class PlaceService {
  // Android emulator -> 10.0.2.2 is the host machine's localhost.
  // Chrome (web), desktop and iOS simulator -> localhost.
  // Real device: replace with your computer's LAN IP, e.g. http://192.168.1.10:8080
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Future<List<Place>> getAllPlace() async {
    final response = await http
        .get(Uri.parse('$baseUrl/api/place/getAllPlace'))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Failed to load places (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
    return data
        .map((e) => Place.fromJson(e as Map<String, dynamic>, baseUrl: baseUrl))
        .toList();
  }
}
