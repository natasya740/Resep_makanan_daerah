import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/resep_model.dart';
import '../services/api_service.dart';

class FavoritProvider with ChangeNotifier {
  List<ResepModel> _favoritList = [];
  Set<int> _favoriteIds = {};
  bool _isLoading = false;
  String _error = '';

  List<ResepModel> get favoritList => _favoritList;
  bool get isLoading => _isLoading;
  String get error => _error;

  Future<void> getFavorit() async {
    _isLoading = true;
    _error = '';
    // notifyListeners(); // Hindari pemanggilan ini secara berulang untuk mencegah flickering saat load

    try {
      final response = await ApiService.get('/favorit');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        
        _favoritList = list.map((e) {
          final resepData = e['resep'] ?? {};
          return ResepModel.fromJson(resepData);
        }).toList();
        
        _favoriteIds = _favoritList.map((e) => e.id).toSet();
      } else {
        _error = 'Gagal memuat favorit';
      }
    } catch (e) {
      _error = 'Gagal memuat favorit';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> toggleFavorit(ResepModel resep) async {
    final isAlreadyFavorite = _favoriteIds.contains(resep.id);
    
    // 1. Optimistic Update (UI Langsung Berubah)
    if (isAlreadyFavorite) {
      _favoriteIds.remove(resep.id);
      _favoritList.removeWhere((r) => r.id == resep.id);
    } else {
      _favoriteIds.add(resep.id);
      _favoritList.add(resep);
    }
    notifyListeners(); // UI langsung bereaksi

    // 2. Request ke Server
    try {
      if (isAlreadyFavorite) {
        final response = await ApiService.delete('/favorit/${resep.id}');
        if (response.statusCode == 200 || response.statusCode == 204) {
          return true;
        } else {
          // Rollback jika gagal
          _favoriteIds.add(resep.id);
          _favoritList.add(resep);
          notifyListeners();
          return false;
        }
      } else {
        final response = await ApiService.postJson('/favorit', {'resep_id': resep.id});
        if (response.statusCode == 201 || response.statusCode == 200) {
          return true;
        } else {
          // Rollback jika gagal
          _favoriteIds.remove(resep.id);
          _favoritList.removeWhere((r) => r.id == resep.id);
          notifyListeners();
          return false;
        }
      }
    } catch (e) {
      // Rollback jika terjadi exception
      if (isAlreadyFavorite) {
        _favoriteIds.add(resep.id);
        _favoritList.add(resep);
      } else {
        _favoriteIds.remove(resep.id);
        _favoritList.removeWhere((r) => r.id == resep.id);
      }
      notifyListeners();
      return false;
    }
  }
  
  bool isFavorite(int resepId) {
    return _favoriteIds.contains(resepId);
  }
}
