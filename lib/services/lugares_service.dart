import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:app_turismo/models/lugares_model.dart';

class LugaresService {
  String url = 'https://guiaturismo.onrender.com/lugares';
  int pagina = 1;
  int limite = 10;

  Future<List<LugaresModel>> buscarLugares() async {
    try {
      final response = await http.get(
        Uri.parse('$url?pagina=$pagina&limite=$limite'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'];
        return data.map((item) => LugaresModel.fromJson(item)).toList();
      } else {
        throw Exception('Erro na requisição. Código: ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }
}