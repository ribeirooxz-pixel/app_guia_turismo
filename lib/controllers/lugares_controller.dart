import 'package:flutter/material.dart';
import 'package:app_turismo/models/lugares_model.dart';
import 'package:app_turismo/services/lugares_service.dart';

class LugaresController extends ChangeNotifier {
  bool carregando = false;
  String? erro = "";
  List<LugaresModel> _lugares = [];
  List<LugaresModel> get lugares => _lugares;

  LugaresController() {
    listarLugares();
  }

  /// Carrega os lugares da API e atualiza o estado da tela.
  Future<void> listarLugares() async {
    carregando = true;
    erro = "";
    notifyListeners();

    try {
      final lugaresService = LugaresService();
      final listaLugares = await lugaresService.buscarTodosLugares();

      _lugares = listaLugares;
    } catch (e) {
      erro = 'Erro: $e';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}
