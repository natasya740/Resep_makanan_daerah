import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/kategori_model.dart';
import '../models/resep_model.dart';
import '../services/api_service.dart';

class ResepProvider with ChangeNotifier {
  List<KategoriModel> _kategoriList = [];
  List<ResepModel> _resepPopuler = [];
  List<ResepModel> _resepTerbaru = [];
  List<ResepModel> _semuaResep = [];
  ResepModel? _detailResep;
  
  bool _isLoadingKategori = false;
  bool _isLoadingPopuler = false;
  bool _isLoadingTerbaru = false;
  bool _isLoadingSemua = false;
  bool _isLoadingDetail = false;
  
  String _errorKategori = '';
  String _errorPopuler = '';
  String _errorTerbaru = '';
  String _errorSemua = '';
  String _errorDetail = '';

  List<KategoriModel> get kategoriList => _kategoriList;
  List<ResepModel> get resepPopuler => _resepPopuler;
  List<ResepModel> get resepTerbaru => _resepTerbaru;
  List<ResepModel> get semuaResep => _semuaResep;
  ResepModel? get detailResep => _detailResep;

  bool get isLoadingKategori => _isLoadingKategori;
  bool get isLoadingPopuler => _isLoadingPopuler;
  bool get isLoadingTerbaru => _isLoadingTerbaru;
  bool get isLoadingSemua => _isLoadingSemua;
  bool get isLoadingDetail => _isLoadingDetail;

  String get errorKategori => _errorKategori;
  String get errorPopuler => _errorPopuler;
  String get errorTerbaru => _errorTerbaru;
  String get errorSemua => _errorSemua;
  String get errorDetail => _errorDetail;

  Future<void> getKategori() async {
    _isLoadingKategori = true;
    _errorKategori = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/kategori');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _kategoriList = list.map((e) => KategoriModel.fromJson(e)).toList();
      } else {
        _errorKategori = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorKategori = 'Gagal mengambil data';
    }

    _isLoadingKategori = false;
    notifyListeners();
  }

  Future<void> getResepPopuler({int? kategoriId}) async {
    _isLoadingPopuler = true;
    _errorPopuler = '';
    notifyListeners();

    try {
      final endpoint = kategoriId != null ? '/resep/populer?kategori_id=$kategoriId' : '/resep/populer';
      final response = await ApiService.get(endpoint);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _resepPopuler = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorPopuler = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorPopuler = 'Gagal mengambil data';
    }

    _isLoadingPopuler = false;
    notifyListeners();
  }

  Future<void> getResepTerbaru({int? kategoriId}) async {
    _isLoadingTerbaru = true;
    _errorTerbaru = '';
    notifyListeners();

    try {
      final endpoint = kategoriId != null ? '/resep/terbaru?kategori_id=$kategoriId' : '/resep/terbaru';
      final response = await ApiService.get(endpoint);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _resepTerbaru = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorTerbaru = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorTerbaru = 'Gagal mengambil data';
    }

    _isLoadingTerbaru = false;
    notifyListeners();
  }

  Future<void> getResep() async {
    _isLoadingSemua = true;
    _errorSemua = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/resep');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _semuaResep = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorSemua = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorSemua = 'Gagal mengambil data';
    }

    _isLoadingSemua = false;
    notifyListeners();
  }

  Future<void> searchResep(String query) async {
    _isLoadingSemua = true;
    _errorSemua = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/resep?search=$query');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _semuaResep = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorSemua = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorSemua = 'Gagal mengambil data';
    }

    _isLoadingSemua = false;
    notifyListeners();
  }

  Future<void> filterKategori(int kategoriId) async {
    _isLoadingSemua = true;
    _errorSemua = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/resep?kategori_id=$kategoriId');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _semuaResep = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorSemua = 'Gagal mengambil data';
      }
    } catch (e) {
      _errorSemua = 'Gagal mengambil data';
    }

    _isLoadingSemua = false;
    notifyListeners();
  }

  Future<void> filterResepAdvanced({
    String? daerah,
    String? jenisMasakan,
    String? kategoriId,
    double? waktuMemasak,
    String? tingkatKesulitan,
    String? rating,
  }) async {
    _isLoadingSemua = true;
    _errorSemua = '';
    notifyListeners();

    try {
      final queryParams = <String>[];
      if (daerah != null && daerah != 'Semua') queryParams.add('daerah=$daerah');
      if (jenisMasakan != null && jenisMasakan != 'Semua Jenis') queryParams.add('jenis_masakan=$jenisMasakan');
      if (kategoriId != null && kategoriId != 'Semua') queryParams.add('kategori_id=$kategoriId');
      if (waktuMemasak != null) queryParams.add('waktu_memasak=${waktuMemasak.toInt()}');
      if (tingkatKesulitan != null && tingkatKesulitan != 'Semua') queryParams.add('tingkat_kesulitan=$tingkatKesulitan');
      if (rating != null && rating != 'Semua') {
        final ratingValue = rating.replaceAll('+', '').trim();
        queryParams.add('rating=$ratingValue');
      }

      final queryString = queryParams.isNotEmpty ? '?${queryParams.join('&')}' : '';
      
      // Use /api/filter or fallback to /api/resep if the backend uses /api/resep for filtering
      // Based on prompt "GET /api/filter", we'll use /api/filter
      final endpoint = queryParams.isNotEmpty ? '/filter$queryString' : '/resep';
      
      final response = await ApiService.get(endpoint);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List list = data['data'] ?? [];
        _semuaResep = list.map((e) => ResepModel.fromJson(e)).toList();
      } else {
        _errorSemua = 'Gagal mengambil data filter';
      }
    } catch (e) {
      _errorSemua = 'Gagal mengambil data filter';
    }

    _isLoadingSemua = false;
    notifyListeners();
  }
  
  Future<void> getDetailResep(int id) async {
    _isLoadingDetail = true;
    _errorDetail = '';
    notifyListeners();

    try {
      final response = await ApiService.get('/resep/$id');
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        _detailResep = ResepModel.fromJson(data['data'] ?? data);
      } else {
        _errorDetail = 'Gagal mengambil detail resep';
      }
    } catch (e) {
      _errorDetail = 'Terjadi kesalahan: $e';
    }

    _isLoadingDetail = false;
    notifyListeners();
  }
}
