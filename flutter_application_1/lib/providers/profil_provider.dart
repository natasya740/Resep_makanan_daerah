import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/profil_model.dart';
import '../services/api_service.dart';

class ProfilProvider with ChangeNotifier {
  ProfilModel? _profil;
  bool _isLoading = false;

  ProfilModel? get profil => _profil;
  bool get isLoading => _isLoading;

  Future<void> getProfil() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await ApiService.get('/user');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _profil = ProfilModel.fromJson(data['data'] ?? data);
      }
    } catch (e) {
      // Ignore
    }

    _isLoading = false;
    notifyListeners();
  }

  void logout() {
    // Implement logout logic
  }
}
