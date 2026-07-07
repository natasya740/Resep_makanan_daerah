import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiService {
  // ── GET ──────────────────────────────────────────────────────────────
  static Future<http.Response> get(String endpoint) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    return await http.get(url, headers: await _headers());
  }

  // ── POST (form-encoded) ──────────────────────────────────────────────
  static Future<http.Response> post(
      String endpoint, Map<String, String> body) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    return await http.post(url, headers: await _headers(), body: body);
  }

  // ── POST (JSON body) ─────────────────────────────────────────────────
  static Future<http.Response> postJson(
      String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    final headers = await _headers();
    headers['Content-Type'] = 'application/json';
    
    final bodyJson = jsonEncode(body);
    
    print('================ API REQUEST ================');
    print('Method : POST');
    print('URL    : $url');
    print('Body   : $bodyJson');
    print('=============================================');

    final response = await http.post(url, headers: headers, body: bodyJson);
    
    print('================ API RESPONSE ===============');
    print('Status : ${response.statusCode}');
    print('Body   : ${response.body}');
    print('=============================================');
    
    return response;
  }

  // ── DELETE ───────────────────────────────────────────────────────────
  static Future<http.Response> delete(String endpoint) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    return await http.delete(url, headers: await _headers());
  }

  // ── PUT (JSON body) ──────────────────────────────────────────────────
  static Future<http.Response> putJson(
      String endpoint, Map<String, dynamic> body) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    final headers = await _headers();
    headers['Content-Type'] = 'application/json';
    return await http.put(url, headers: headers, body: jsonEncode(body));
  }

  // ── Multipart POST (with file upload) ────────────────────────────────
  static Future<http.StreamedResponse> multipartPost(
      String endpoint, Map<String, String> fields, {
      String? filePath, 
      Uint8List? imageBytes,
      String? imageFilename,
      String fileField = 'foto'
  }) async {
    final url = Uri.parse('${AppConfig.baseUrl}$endpoint');
    final request = http.MultipartRequest('POST', url);
    final headers = await _headers();
    request.headers.addAll(headers);
    request.fields.addAll(fields);
    
    if (imageBytes != null && imageFilename != null) {
      request.files.add(http.MultipartFile.fromBytes(fileField, imageBytes, filename: imageFilename));
    } else if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
    }
    
    return await request.send();
  }

  // ── HEADERS ──────────────────────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // ── AUTH HELPERS ─────────────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_data');
    await prefs.remove('remember_me');
  }
}
