import 'dart:convert';

import 'package:app_turismo/models/lugares_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class FavoritosService {
  final String url = 'https://guiaturismo.onrender.com/favoritos';

  /// Adiciona um lugar aos favoritos usando o JWT da API.
  Future<void> favoritar(int id, String token) async {
    try {
      final response = await http.post(
        Uri.parse('$url/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode >= 200 && response.statusCode < 300) {
        debugPrint("FAVORITO $id: Favoritado!");
      } else {
        throw Exception("Erro ao favoritar. ${response.body}");
      }
    } catch (e) {
      rethrow; //Lança a exceção para ser tratada no controller
    }
  }

  /// Lista os favoritos associados ao usuário autenticado.
  Future<List<LugaresModel>> listarFavoritos(String token) async {
    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        Map<String, dynamic> dados = json.decode(response.body);
        final List<dynamic> data = dados['data'];
        return data.map((item) => LugaresModel.fromJson(item)).toList();
      } else {
        throw Exception('Erro Código: ${response.body}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Remove um lugar dos favoritos usando o JWT da API.
  Future<void> desFavoritar(int id, String token) async {
    final response = await http.delete(
      Uri.parse('$url/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Erro ao desfavoritar: ${response.statusCode}');
    }
  }
}
