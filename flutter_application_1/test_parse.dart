import 'dart:convert';
import 'lib/models/resep_model.dart';

void main() async {
  final jsonStr = '''[{"id":5,"user_id":3,"kategori_id":1,"nama_resep":"zzzzzzzzzz","asal_daerah":"Bengkulu","deskripsi":"zzzzzzzz","foto":"resep\/IEyGjqxdUdYjHSvZZxTjKBkotZ9UPIjHzZSV5HPM.png","foto_url":"http:\/\/192.168.1.6:8000\/api\/file\/resep\/IEyGjqxdUdYjHSvZZxTjKBkotZ9UPIjHzZSV5HPM.png?v=1783259984","waktu_memasak":"30 menit","tingkat_kesulitan":"Sedang","jenis_masakan":"Tradisional","porsi":"1","section":"biasa","status":"pending","created_at":"2026-07-05T12:10:31.000000Z","updated_at":"2026-07-05T13:59:44.000000Z","favorit_count":0,"rating_rata_rata":0},{"id":6,"user_id":3,"kategori_id":1,"nama_resep":"aaaaaaaa","asal_daerah":"Bengkulu","deskripsi":"aaaaaaaa","foto":"resep\/5OfnZPX9GbtV55ygOoUFcLYffY7JZOGEXkfpJ3HF.png","foto_url":"http:\/\/192.168.1.6:8000\/api\/file\/resep\/5OfnZPX9GbtV55ygOoUFcLYffY7JZOGEXkfpJ3HF.png?v=1783259984","waktu_memasak":"30 menit","tingkat_kesulitan":"Sedang","jenis_masakan":"Tradisional","porsi":"1","section":"biasa","status":"pending","created_at":"2026-07-05T12:14:39.000000Z","updated_at":"2026-07-05T13:59:44.000000Z","favorit_count":0,"rating_rata_rata":0},{"id":7,"user_id":3,"kategori_id":1,"nama_resep":"jjjjjjjj","asal_daerah":"Bengkulu","deskripsi":"lllllllllll","foto":"resep\/JUOc2QM9fg7ObX2edVvw36EzJhFSK3wSaD8wlJwd.png","foto_url":"http:\/\/192.168.1.6:8000\/api\/file\/resep\/JUOc2QM9fg7ObX2edVvw36EzJhFSK3wSaD8wlJwd.png?v=1783260891","waktu_memasak":"30 menit","tingkat_kesulitan":"Sedang","jenis_masakan":"Tradisional","porsi":"1","section":"biasa","status":"pending","created_at":"2026-07-05T14:14:51.000000Z","updated_at":"2026-07-05T14:14:51.000000Z","favorit_count":0,"rating_rata_rata":0}]''';
  
  final List list = json.decode(jsonStr);
  
  for (var i = 0; i < list.length; i++) {
    try {
      final model = ResepModel.fromJson(list[i]);
      print('SUCCESS [\$i]: \${model.id} - \${model.namaResep}');
    } catch (e, stack) {
      print('ERROR at index \$i: \$e');
      print(stack);
    }
  }
}
