import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class CameraService {
  static const String _baseUrl = 'https://guiaturismo.onrender.com';
  final ImagePicker _image = ImagePicker();

  /// Abre a galeria e retorna a imagem escolhida, se houver.
  Future<File?> pegarGaleria() async {
    final XFile? imagem = await _image.pickImage(source: ImageSource.gallery);
    if (imagem == null) return null;
    return File(imagem.path);
  }

  /// Abre a câmera e retorna a foto capturada, se houver.
  Future<File?> pegarCamera() async {
    final XFile? imagem = await _image.pickImage(source: ImageSource.camera);
    if (imagem == null) return null;
    return File(imagem.path);
  }

  /// Envia uma imagem à galeria de um lugar com o JWT da API.
  Future<void> adicionarGaleria(int lugarId, File imagem, String token) async {
    final extensao = imagem.path.toLowerCase().split('.').last;
    final subtipo = switch (extensao) {
      'jpg' || 'jpeg' => 'jpeg',
      'png' => 'png',
      'webp' => 'webp',
      _ => throw ArgumentError('Formato de imagem não suportado.'),
    };
    final request =
        http.MultipartRequest(
            'POST',
            Uri.parse('$_baseUrl/lugares/$lugarId/galeria'),
          )
          ..headers['Authorization'] = 'Bearer $token'
          ..files.add(
            await http.MultipartFile.fromPath(
              'foto',
              imagem.path,
              contentType: MediaType('image', subtipo),
            ),
          );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Erro ao enviar foto (${response.statusCode}): $responseBody',
      );
    }
  }
}
