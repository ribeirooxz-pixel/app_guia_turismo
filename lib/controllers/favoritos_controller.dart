import 'package:app_turismo/models/lugares_model.dart';
import 'package:app_turismo/services/favoritos_service.dart';
import 'package:app_turismo/services/session_service.dart';
import 'package:flutter/material.dart';

class FavoritosController extends ChangeNotifier {
  List<LugaresModel> _favoritos = [];
  bool carregando = false;
  String erro = '';
  List<LugaresModel> get favoritos => _favoritos;

  /// Informa se o lugar já está marcado como favorito.
  bool isFavorito(int id) => _favoritos.any((favorito) => favorito.id == id);

  /// Adiciona ou remove um lugar dos favoritos na API.
  Future<void> alternarFavorito(LugaresModel lugar) async {
    final id = lugar.id;
    if (id == null) return;

    carregando = true;
    erro = '';
    notifyListeners();
    try {
      final token = await SessionService().pegarToken();
      if (token == null) {
        erro = 'Faça login para favoritar lugares.';
        return;
      }
      if (isFavorito(id)) {
        await FavoritosService().desFavoritar(id, token);
        _favoritos.removeWhere((favorito) => favorito.id == id);
      } else {
        await FavoritosService().favoritar(id, token);
        _favoritos.add(lugar);
      }
    } catch (e) {
      erro = 'Erro ao atualizar favorito: $e';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Busca os favoritos do usuário autenticado.
  Future<void> listarFavoritos() async {
    carregando = true;
    erro = '';
    notifyListeners();
    try {
      final token = await SessionService().pegarToken();
      if (token == null) {
        erro = 'Faça login para ver seus favoritos.';
        return;
      }
      _favoritos = await FavoritosService().listarFavoritos(token);
    } catch (e) {
      erro = 'Erro ao listar favoritos: $e';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}
