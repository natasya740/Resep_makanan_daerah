import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class AdminProvider extends ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  List<dynamic> _users = [];
  List<dynamic> _pendingResep = [];
  List<dynamic> _allResep = [];
  
  bool _isLoading = false;
  String? _error;
  String? _token;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  List<dynamic> get users => _users;
  List<dynamic> get pendingResep => _pendingResep;
  List<dynamic> get allResep => _allResep;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void updateToken(String? token) {
    _token = token;
  }

  Future<void> fetchDashboard() async {
    if (_token == null) return;
    _setLoading(true);
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/admin/dashboard'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _dashboardData = data['data'];
        _error = null;
      } else {
        _error = 'Gagal mengambil data dashboard';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchUsers() async {
    if (_token == null) return;
    _setLoading(true);
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/admin/users'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _users = data['data'];
        _error = null;
      } else {
        _error = 'Gagal mengambil data pengguna';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchPendingResep() async {
    if (_token == null) return;
    _setLoading(true);
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/admin/resep/pending'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _pendingResep = data['data'];
        _error = null;
      } else {
        _error = 'Gagal mengambil resep pending';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<void> fetchAllResep() async {
    if (_token == null) return;
    _setLoading(true);
    try {
      // get all approved resep or all resep? API has ?status=pending or approved
      final response = await http.get(
        Uri.parse('${AppConfig.baseUrl}/admin/resep?status=approved'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _allResep = data['data'];
        _error = null;
      } else {
        _error = 'Gagal mengambil semua resep';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
  }

  Future<bool> updateUserStatus(int id, String status) async {
    if (_token == null) return false;
    try {
      final response = await http.put(
        Uri.parse('${AppConfig.baseUrl}/admin/users/$id/status'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
        body: {'status': status},
      );

      if (response.statusCode == 200) {
        await fetchUsers(); // refresh
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<bool> deleteUser(int id) async {
    if (_token == null) return false;
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.baseUrl}/admin/users/$id'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        await fetchUsers(); // refresh
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<bool> updateResepStatus(int id, String status) async {
    if (_token == null) return false;
    try {
      final response = await http.put(
        Uri.parse('${AppConfig.baseUrl}/admin/resep/$id/status'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
        body: {'status': status},
      );

      if (response.statusCode == 200) {
        await fetchPendingResep(); // refresh pending
        await fetchAllResep();     // refresh all
        await fetchDashboard();    // refresh dashboard stats
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<bool> updateResepSection(int id, String section) async {
    if (_token == null) return false;
    try {
      final response = await http.put(
        Uri.parse('${AppConfig.baseUrl}/admin/resep/$id/section'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
        body: {'section': section},
      );

      if (response.statusCode == 200) {
        await fetchAllResep();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  /// Admin membuat resep baru via multipart POST
  Future<bool> createResep({
    required Map<String, String> fields,
    Uint8List? imageBytes,
    String? imageFilename,
  }) async {
    if (_token == null) return false;
    _setLoading(true);
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/admin/resep');
      final request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });
      request.fields.addAll(fields);
      if (imageBytes != null && imageFilename != null) {
        request.files.add(http.MultipartFile.fromBytes('foto', imageBytes, filename: imageFilename));
      }

      final response = await request.send();
      final respBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchDashboard();
        await fetchAllResep();
        _setLoading(false);
        return true;
      } else {
        _error = 'Gagal menambahkan resep: $respBody';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
    return false;
  }

  /// Admin mengupdate resep via multipart POST (_method=PUT)
  Future<bool> updateResep({
    required int id,
    required Map<String, String> fields,
    Uint8List? imageBytes,
    String? imageFilename,
  }) async {
    if (_token == null) return false;
    _setLoading(true);
    try {
      final url = Uri.parse('${AppConfig.baseUrl}/admin/resep/$id');
      final request = http.MultipartRequest('POST', url);
      request.headers.addAll({
        'Authorization': 'Bearer $_token',
        'Accept': 'application/json',
      });
      fields['_method'] = 'PUT';
      request.fields.addAll(fields);
      if (imageBytes != null && imageFilename != null) {
        request.files.add(http.MultipartFile.fromBytes('foto', imageBytes, filename: imageFilename));
      }

      final response = await request.send();
      final respBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchDashboard();
        await fetchAllResep();
        _setLoading(false);
        return true;
      } else {
        _error = 'Gagal memperbarui resep: $respBody';
      }
    } catch (e) {
      _error = e.toString();
    }
    _setLoading(false);
    return false;
  }

  /// Admin menghapus resep
  Future<bool> deleteResep(int id) async {
    if (_token == null) return false;
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.baseUrl}/admin/resep/$id'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        await fetchDashboard();
        await fetchAllResep();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  void _setLoading(bool val) {
    _isLoading = val;
    notifyListeners();
  }
}

