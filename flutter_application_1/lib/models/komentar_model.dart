class KomentarModel {
  final int id;
  final int userId;
  final String namaUser;
  final String fotoUser;
  final int rating;
  final String komentar;
  final String waktu;

  KomentarModel({
    required this.id,
    required this.userId,
    required this.namaUser,
    required this.fotoUser,
    required this.rating,
    required this.komentar,
    required this.waktu,
  });

  factory KomentarModel.fromJson(Map<String, dynamic> json) {
    return KomentarModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      userId: json['user_id'] is int ? json['user_id'] : int.tryParse(json['user_id'].toString()) ?? 0,
      namaUser: json['user']?['nama'] ?? 'Unknown',
      fotoUser: json['user']?['foto'] ?? '',
      rating: json['rating'] is int ? json['rating'] : int.tryParse(json['rating'].toString()) ?? 0,
      komentar: json['komentar'] ?? '',
      waktu: json['created_at'] ?? '',
    );
  }
}
