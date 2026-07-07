class KategoriModel {
  final int id;
  final String namaKategori;
  final int? resepCount;

  KategoriModel({
    required this.id,
    required this.namaKategori,
    this.resepCount,
  });

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      namaKategori: json['nama_kategori'] ?? '',
      resepCount: json['resep_count'] != null ? int.tryParse(json['resep_count'].toString()) : null,
    );
  }
}
