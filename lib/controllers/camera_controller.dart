import 'dart:io';

import 'package:flutter/material.dart';
import 'package:app_turismo/services/camera_service.dart';
import 'package:app_turismo/services/session_service.dart';

class CameraController extends ChangeNotifier {
  final CameraService _service = CameraService();
  bool carregando = false;
  String erro = '';

  File? _imagemSelecionada;
  File? get imagemSelecionada => _imagemSelecionada;

  /// Remove a imagem selecionada e a mensagem de erro atual.
  void limparSelecao() {
    _imagemSelecionada = null;
    erro = '';
    notifyListeners();
  }

  /// Seleciona uma imagem da galeria do dispositivo.
  Future<void> pegarImagem() async {
    carregando = true;
    erro = '';
    notifyListeners();

    try {
      final imagem = await _service.pegarGaleria();
      if (imagem != null) _imagemSelecionada = imagem;
    } catch (error) {
      erro = 'Erro ao pegar imagem: $error';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Abre a câmera e guarda a foto capturada.
  Future<void> tirarFoto() async {
    carregando = true;
    erro = '';
    notifyListeners();

    try {
      final imagem = await _service.pegarCamera();
      if (imagem != null) _imagemSelecionada = imagem;
    } catch (error) {
      erro = 'Erro ao usar câmera: $error';
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Envia a imagem selecionada para a galeria do lugar.
  Future<bool> enviarFoto(int lugarId) async {
    final imagem = _imagemSelecionada;
    if (imagem == null) {
      erro = 'Selecione ou tire uma foto antes de enviar.';
      notifyListeners();
      return false;
    }

    carregando = true;
    erro = '';
    notifyListeners();

    try {
      final token = await SessionService().pegarToken();
      if (token == null || token.isEmpty) {
        erro = 'Faça login para adicionar uma foto ao lugar.';
        return false;
      }
      await _service.adicionarGaleria(lugarId, imagem, token);
      return true;
    } catch (error) {
      erro = 'Erro ao enviar foto: $error';
      return false;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }
}
