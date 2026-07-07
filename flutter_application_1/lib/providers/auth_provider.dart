import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  AuthStatus _status = AuthStatus.initial;
  UserModel? _user;
  String? _token;
  String? _errorMessage;
  bool _rememberMe = false;

  // ── Getters ──────────────────────────────────────────────────────────
  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get token => _token;
  String? get errorMessage => _errorMessage;
  bool get rememberMe => _rememberMe;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _loadFromPrefs();
  }

  // ── Load saved session ───────────────────────────────────────────────
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');

    if (savedToken != null && userJson != null) {
      _token = savedToken;
      _user = UserModel.fromJson(jsonDecode(userJson));
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ── Toggle Remember Me ───────────────────────────────────────────────
  void toggleRememberMe(bool? value) {
    _rememberMe = value ?? false;
    notifyListeners();
  }

  // ── LOGIN ────────────────────────────────────────────────────────────
  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.postJson('/login', {
        'email': email,
        'password': password,
      });

      dynamic body;
      try {
        body = jsonDecode(response.body);
      } catch (e) {
        _errorMessage = 'Server Error (${response.statusCode}): ${response.body}';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(body);
        _token = authResponse.token;
        _user = authResponse.user;
        _status = AuthStatus.authenticated;

        // Simpan ke SharedPreferences
        await _saveSession(authResponse.token, authResponse.user);

        notifyListeners();
        return true;
      } else {
        _errorMessage = body['message'] ?? 'Login gagal. (${response.statusCode})';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Exception: $e';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  // ── REGISTER ─────────────────────────────────────────────────────────
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.postJson('/register', {
        'nama': name, // Sesuai spesifikasi backend ("nama")
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      });

      dynamic body;
      try {
        body = jsonDecode(response.body);
      } catch (e) {
        _errorMessage = 'Server Error (${response.statusCode}): ${response.body}';
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return true;
      } else {
        // Handle validation errors (Laravel style)
        if (body['errors'] != null) {
          final errors = body['errors'] as Map<String, dynamic>;
          final firstError = errors.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            _errorMessage = firstError.first.toString();
          } else {
            _errorMessage = firstError.toString();
          }
        } else {
          _errorMessage = body['message'] ?? 'Error (${response.statusCode})';
        }
        _status = AuthStatus.error;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Exception: $e';
      _status = AuthStatus.error;
      notifyListeners();
      return false;
    }
  }

  // ── LOGOUT ───────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      await ApiService.postJson('/logout', {});
    } catch (_) {}
    await ApiService.clearToken();
    _token = null;
    _user = null;
    _rememberMe = false;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  // ── REFRESH PROFILE ───────────────────────────────────────────────────
  Future<void> refreshProfile() async {
    try {
      final response = await ApiService.get('/profile');
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final userData = body['data'] ?? body['user'] ?? body;
        _user = UserModel.fromJson(userData);
        // Persist updated user data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(_user!.toJson()));
        notifyListeners();
      }
    } catch (_) {}
  }

  // ── UPDATE PROFILE ────────────────────────────────────────────────────
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? phone,
    String? gender,
    String? birthDate,
    String? address,
    String? city,
    String? province,
    String? filePath,
  }) async {
    try {
      final fields = <String, String>{
        'nama': name,
        '_method': 'PUT',
      };
      
      if (phone != null) fields['phone'] = phone;
      if (gender != null) fields['gender'] = gender;
      if (birthDate != null) fields['birth_date'] = birthDate;
      if (address != null) fields['address'] = address;
      if (city != null) fields['city'] = city;
      if (province != null) fields['province'] = province;

      final response = await ApiService.multipartPost(
        '/profile',
        fields,
        filePath: filePath,
        fileField: 'foto',
      );
      final respBody = await response.stream.bytesToString();
      if (response.statusCode == 200) {
        final body = jsonDecode(respBody);
        final userData = body['data'] ?? body['user'] ?? body;
        _user = UserModel.fromJson(userData);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_data', jsonEncode(_user!.toJson()));
        notifyListeners();
        return {'success': true};
      } else {
        final body = jsonDecode(respBody);
        return {'success': false, 'message': body['message'] ?? 'Gagal update profil'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── UPDATE PASSWORD ───────────────────────────────────────────────────
  Future<Map<String, dynamic>> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    try {
      final response = await ApiService.putJson('/profile/password', {
        'current_password': currentPassword,
        'password': newPassword,
        'password_confirmation': confirmPassword,
      });
      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        final body = jsonDecode(response.body);
        return {'success': false, 'message': body['message'] ?? 'Gagal ganti password'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Error: $e'};
    }
  }

  // ── Cek apakah sudah login (untuk SplashScreen) ───────────────────────
  Future<bool> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');
    final userJson = prefs.getString('user_data');

    if (savedToken != null && userJson != null) {
      _token = savedToken;
      _user = UserModel.fromJson(jsonDecode(userJson));
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    return false;
  }

  // ── Simpan session ke SharedPreferences ──────────────────────────────
  Future<void> _saveSession(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('user_data', jsonEncode(user.toJson()));
    await prefs.setBool('remember_me', _rememberMe);
  }

  // ── Reset error ───────────────────────────────────────────────────────
  void clearError() {
    _errorMessage = null;
    if (_status == AuthStatus.error) {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }
}
