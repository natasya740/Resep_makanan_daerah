import 'kategori_model.dart';
import 'komentar_model.dart';

class BahanModel {
  final int id;
  final String namaBahan;
  
  BahanModel({required this.id, required this.namaBahan});
  
  factory BahanModel.fromJson(Map<String, dynamic> json) {
    return BahanModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      namaBahan: json['nama_bahan'] ?? '',
    );
  }
}

class LangkahModel {
  final int id;
  final int urutan;
  final String deskripsi;
  
  LangkahModel({required this.id, required this.urutan, required this.deskripsi});
  
  factory LangkahModel.fromJson(Map<String, dynamic> json) {
    return LangkahModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      urutan: json['urutan'] is int ? json['urutan'] : int.tryParse(json['urutan'].toString()) ?? 0,
      deskripsi: json['deskripsi'] ?? '',
    );
  }
}

class ResepModel {
  final int id;
  final String namaResep;
  final String deskripsi;
  final String asalDaerah;
  final int durasi;
  final double rating;
  final int totalUlasan;
  final String foto;
  final String fotoUrl;
  final int porsi;
  final String pembuat;
  final KategoriModel? kategori;
  final List<BahanModel> bahan;
  final List<LangkahModel> langkah;
  final List<KomentarModel> komentar;
  final String tingkatKesulitan;
  final String? tips;
  final String createdAt;
  final String status;
  final String? jenisMasakan;
  final String section;

  ResepModel({
    required this.id,
    required this.namaResep,
    required this.deskripsi,
    required this.asalDaerah,
    required this.durasi,
    required this.rating,
    required this.foto,
    this.fotoUrl = '',
    this.porsi = 1,
    this.totalUlasan = 0,
    this.pembuat = '',
    this.kategori,
    this.bahan = const [],
    this.langkah = const [],
    this.komentar = const [],
    this.tingkatKesulitan = 'Sedang',
    this.tips,
    this.createdAt = '',
    this.status = 'pending',
    this.jenisMasakan,
    this.section = 'biasa',
  });

  factory ResepModel.fromJson(Map<String, dynamic> json) {
    // Menangani average_rating atau rating
    final rawRating = json['average_rating'] ?? json['rating'];
    final parsedRating = rawRating is double
        ? rawRating
        : (rawRating is int ? rawRating.toDouble() : double.tryParse(rawRating?.toString() ?? '') ?? 0.0);

    // Menangani total_rating atau total_ulasan
    final rawTotal = json['total_rating'] ?? json['total_ulasan'];
    final parsedTotal = rawTotal is int
        ? rawTotal
        : int.tryParse(rawTotal?.toString() ?? '') ?? 0;
        
    // Menangani pembuat
    String parsedPembuat = '';
    if (json['pembuat'] != null) {
      if (json['pembuat'] is String) {
        parsedPembuat = json['pembuat'];
      } else if (json['pembuat'] is Map) {
        parsedPembuat = json['pembuat']['name'] ?? json['pembuat']['nama'] ?? 'Unknown';
      }
    } else if (json['user'] != null && json['user'] is Map) {
      parsedPembuat = json['user']['name'] ?? json['user']['nama'] ?? 'Unknown';
    }

    return ResepModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      namaResep: json['nama_resep'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      asalDaerah: json['asal_daerah'] ?? '',
      durasi: json['waktu_memasak'] is int 
          ? json['waktu_memasak'] 
          : (int.tryParse(json['waktu_memasak']?.toString() ?? '') ?? 
             (json['durasi_menit'] is int ? json['durasi_menit'] : (json['durasi'] is int ? json['durasi'] : int.tryParse(json['durasi'].toString()) ?? 0))),
      rating: parsedRating,
      totalUlasan: parsedTotal,
      foto: json['foto'] ?? '',
      fotoUrl: json['foto_url'] ?? json['foto'] ?? '',
      porsi: json['porsi'] is int ? json['porsi'] : int.tryParse(json['porsi'].toString()) ?? 1,
      pembuat: parsedPembuat,
      kategori: json['kategori'] != null ? KategoriModel.fromJson(json['kategori']) : null,
      bahan: (json['bahan'] as List?)?.map((e) => BahanModel.fromJson(e)).toList() ?? [],
      langkah: (json['langkah'] as List?)?.map((e) => LangkahModel.fromJson(e)).toList() ?? [],
      komentar: (json['komentar'] as List?)?.map((e) => KomentarModel.fromJson(e)).toList() ?? [],
      tingkatKesulitan: json['tingkat_kesulitan'] ?? 'Sedang',
      tips: json['tips'],
      createdAt: json['created_at'] ?? '',
      status: json['status'] ?? 'pending',
      jenisMasakan: json['jenis_masakan'],
      section: json['section'] ?? 'biasa',
    );
  }
}
