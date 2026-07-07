import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/komentar_model.dart';
import '../services/api_service.dart';

class KomentarProvider with ChangeNotifier {
  List<KomentarModel> _komentarList = [];
  bool _isLoading = false;
  String _error = '';

  List<KomentarModel> get komentarList => _komentarList;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> getKomentar(int resepId) async {
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/resep/$resepId/komentar');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _komentarList = list.map((e) => KomentarModel.fromJson(e)).toList();
      } else {
        _error = 'Gagal memuat komentar';
      }
    } catch (e) {
      _error = 'Gagal memuat komentar';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> tambahKomentar(int resepId, String komentar, int rating) async {
    try {
      final response = await ApiService.post('/resep/$resepId/komentar', {
        'komentar': komentar,
        'rating': rating.toString(),
      });
      if (response.statusCode == 200 || response.statusCode == 201) {
        getKomentar(resepId);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
