import 'dart:convert';
import 'lib/models/resep_model.dart';

void main() {
  final jsonStr = '''
  {
    "id":7,
    "user_id":3,
    "kategori_id":1,
    "nama_resep":"jjjjjjjj",
    "asal_daerah":"Bengkulu",
    "deskripsi":"lllllllllll",
    "foto":"resep/JUOc2QM9fg7ObX2edVvw36EzJhFSK3wSaD8wlJwd.png",
    "foto_url":"http://192.168.1.6:8000/api/file/resep/JUOc2QM9fg7ObX2edVvw36EzJhFSK3wSaD8wlJwd.png?v=1783260891",
    "waktu_memasak":"30 menit",
    "tingkat_kesulitan":"Sedang",
    "jenis_masakan":"Tradisional",
    "porsi":"1",
    "section":"biasa",
    "status":"pending",
    "created_at":"2026-07-05T14:14:51.000000Z",
    "updated_at":"2026-07-05T14:14:51.000000Z",
    "favorit_count":0,
    "rating_rata_rata":0
  }
  ''';
  
  try {
    final map = json.decode(jsonStr);
    final model = ResepModel.fromJson(map);
    print('SUCCESS! id: \${model.id}, nama: \${model.namaResep}, durasi: \${model.durasi}, porsi: \${model.porsi}');
  } catch (e, stack) {
    print('ERROR: \$e\\n\$stack');
  }
}
