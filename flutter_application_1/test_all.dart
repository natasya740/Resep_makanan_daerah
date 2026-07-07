import 'dart:convert';
import 'dart:io';
import 'lib/models/resep_model.dart';

void main() async {
  try {
    final file = File('C:/xampp/htdocs/resep_api/all_recipes.json');
    final jsonStr = await file.readAsString();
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
  } catch (e, stack) {
    print('GLOBAL ERROR: \$e');
    print(stack);
  }
}
