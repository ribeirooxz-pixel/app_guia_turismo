import 'package:flutter/material.dart';
import 'package:app_turismo/models/lugar_model.dart';
import 'package:app_turismo/services/lugares_service.dart';

class LugaresController extends ChangeNotifier {
  bool carregando = false;
  String? erro = "";
  List<LugarModel> _lugares = [];
  List<LugarModel> get lugares => _lugares;

  LugaresController() {
    listarLugares();
  }

  Future<void> listarLugares() async {
    carregando = true;
    erro = "";
    notifyListeners();

    try {
      final lugaresService = LugaresService();
      final listaLugares = await lugaresService.buscarLugares();

      _lugares = listaLugares;
    } catch (e) {
      erro = 'Erro: ${e.toString()}';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}