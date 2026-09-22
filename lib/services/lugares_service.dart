import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:app_turismo/models/lugar_model.dart';

class LugaresService {
  String endpoint = 'https://guiaturismo.onrender.com/lugares';
  int pagina = 1;
  int limite = 10;

  Future<List<LugarModel>> buscarLugares() async {
    try {
      final response = await http.get(
        Uri.parse('$endpoint?pagina=$pagina&limite=$limite'),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        final List<dynamic> data = responseData['data'];
        return data.map((item) => LugarModel.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}