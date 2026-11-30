import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:app_turismo/models/lugares_model.dart';

class LugaresService {
  String url = 'https://guiaturismo.onrender.com/lugares';
  int pagina = 1;
  int limite = 10;

  /// Busca as páginas de lugares até encontrar a última página.
  Future<List<LugaresModel>> buscarTodosLugares() async {
    final todosOsLugares = <LugaresModel>[];
    final paginasVistas = <String>{};
    const maximoDePaginas = 100;

    for (var paginaAtual = 1; paginaAtual <= maximoDePaginas; paginaAtual++) {
      final response = await http.get(
        Uri.parse('$url?pagina=$paginaAtual&limite=$limite'),
      );
      if (response.statusCode != 200) {
        throw Exception('Falha ao carregar locais: ${response.body}');
      }

      final responseData = jsonDecode(response.body) as Map<String, dynamic>;
      final data = responseData['data'] as List<dynamic>;
      final assinatura = data.map(jsonEncode).join('|');
      if (!paginasVistas.add(assinatura)) break;
      todosOsLugares.addAll(
        data.map((item) => LugaresModel.fromJson(item as Map<String, dynamic>)),
      );
      if (data.length < limite) break;
    }
    return todosOsLugares;
  }

  /// Busca a página atual de lugares.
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
