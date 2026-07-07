class ProfilModel {
  final int id;
  final String nama;
  final String email;
  final String foto;

  ProfilModel({
    required this.id,
    required this.nama,
    required this.email,
    required this.foto,
  });

  factory ProfilModel.fromJson(Map<String, dynamic> json) {
    return ProfilModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      nama: json['nama'] ?? '',
      email: json['email'] ?? '',
      foto: json['foto'] ?? '',
    );
  }
}
