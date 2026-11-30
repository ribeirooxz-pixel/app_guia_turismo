import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _temaAtual = ThemeMode.light;

  /// Tema ativo usado pelo MaterialApp.
  ThemeMode get temaAtual => _temaAtual;

  /// Ícone que representa a ação de alternar o tema.
  IconData get iconeAtual {
    return _temaAtual == ThemeMode.light ? Icons.light_mode : Icons.dark_mode;
  }

  /// Alterna entre os temas claro e escuro.
  void alterarTema() {
    _temaAtual = _temaAtual == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;
    notifyListeners();
  }
}
