

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:app_turismo/services/camera_service.dart';

class CameraController extends ChangeNotifier{
  final CameraService _service = CameraService();
    bool carregando = false;
    String erro = "";

    File? _imagemSelecionada;
    File? get imagemSelecionada => _imagemSelecionada;

    Future<void> pegarImagem() async{
      
      carregando = true;
      notifyListeners();

      try{
        _imagemSelecionada = await _service.pegarGaleria();
      } catch(error) {
        erro = "Erro ao pegar imagem $error";
      } finally {
        carregando = false;
        notifyListeners();
      }
    }

   Future<void> tirarFoto() async{
      
      carregando = true;
      notifyListeners();

      try{
        _imagemSelecionada = await _service.pegarCamera();
      } catch(error) {
        erro = "Erro ao usar camera $error";
      } finally {
        carregando = false;
        notifyListeners();
      }
   }
}
