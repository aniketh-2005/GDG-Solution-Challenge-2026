import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import '../constants/app_constants.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final String _base = AppConstants.baseUrl;

  /// Always get a fresh Firebase ID token
  Future<String> _getToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw ApiException(401, 'Not authenticated');
    // forceRefresh=true ensures we never send an expired token
    final token = await user.getIdToken(true);
    return token ?? '';
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  void _checkStatus(http.Response res) {
    if (res.statusCode >= 400) {
      dynamic body;
      try { body = jsonDecode(res.body); } catch (_) { body = {}; }
      final msg = body['detail'] ?? body['error'] ?? 'Error ${res.statusCode}';
      throw ApiException(res.statusCode, msg.toString());
    }
  }

  Future<dynamic> get(String path) async {
    final res = await http
        .get(Uri.parse('$_base$path'), headers: await _headers())
        .timeout(const Duration(seconds: 15));
    _checkStatus(res);
    return jsonDecode(res.body);
  }

  Future<dynamic> post(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(Uri.parse('$_base$path'),
            headers: await _headers(), body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    _checkStatus(res);
    return jsonDecode(res.body);
  }

  /// Public endpoint – no auth token needed
  Future<dynamic> postPublic(String path, Map<String, dynamic> body) async {
    final res = await http
        .post(Uri.parse('$_base$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body))
        .timeout(const Duration(seconds: 15));
    _checkStatus(res);
    return jsonDecode(res.body);
  }
}
