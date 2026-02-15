import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Use localhost when running in a browser (Chrome), otherwise use
// the Android emulator loopback. Change to your machine IP for real devices.
final String backendBaseUrl = kIsWeb || (Platform.isWindows) ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

class Api {
  static Future<Map<String, dynamic>> login(String email, String password, String role,
      {double? latitude, double? longitude}) async {
    final url = Uri.parse('$backendBaseUrl/api/auth/login/');
    final body = {
      'email': email,
      'password': password,
      'role': role,
    };
    if (latitude != null && longitude != null) {
      body['latitude'] = latitude.toString();
      body['longitude'] = longitude.toString();
    }

    try {
      final res = await http.post(url,
          headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
      final data = _tryDecode(res.body);

      if (res.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();
        if (data is Map && data['access'] != null) {
          await prefs.setString('access_token', data['access']);
        }
        if (data is Map && data['refresh'] != null) {
          await prefs.setString('refresh_token', data['refresh']);
        }
        if (data is Map && data['role'] != null) {
          await prefs.setString('role', data['role']);
        }
        return {'ok': true, 'data': data};
      }

      return {'ok': false, 'error': data};
    } catch (e) {
      return {'ok': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> signup(
      String fullName, String phone, String email, String password) async {
    final url = Uri.parse('$backendBaseUrl/api/citizen/signup/');
    final body = {
      'full_name': fullName,
      'phone': phone,
      'email': email,
      'password': password,
    };
    try {
      final res = await http.post(url,
          headers: {'Content-Type': 'application/json'}, body: jsonEncode(body));
      final data = _tryDecode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) return {'ok': true, 'data': data};
      return {'ok': false, 'error': data};
    } catch (e) {
      return {'ok': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  static Future<Map<String, dynamic>> createComplaint(
      String title, String description) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final url = Uri.parse('$backendBaseUrl/api/complaint/create/');
    final headers = {'Content-Type': 'application/json'};
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final res = await http.post(url,
          headers: headers, body: jsonEncode({'title': title, 'description': description}));
      final data = _tryDecode(res.body);
      if (res.statusCode == 200 || res.statusCode == 201) return {'ok': true, 'data': data};
      return {'ok': false, 'error': data};
    } catch (e) {
      return {'ok': false, 'error': 'Network error: ${e.toString()}'};
    }
  }

  static dynamic _tryDecode(String src) {
    try {
      return jsonDecode(src);
    } catch (_) {
      return src;
    }
  }
}
