import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final String url = 'https://guiaturismo.onrender.com/login';

  /// Envia e-mail e senha ao endpoint convencional de login.
  Future<Map> autenticar(String email, String senha) async {
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "senha": senha}),
      );
      final dados = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return dados['data'];
      } else {
        debugPrint(dados.toString());
        throw Exception(dados['message'] ?? 'Falha na autenticação.');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Tenta enviar o Firebase ID Token ao endpoint de cadastro existente.
  /// A API precisa validar esse token e devolver o JWT próprio do app.
  Future<Map<String, dynamic>> autenticarComGoogle(
    String firebaseIdToken,
  ) async {
    return _postJson('/usuarios', {'firebaseIdToken': firebaseIdToken});
  }

  /// Envia JSON à API e valida o formato básico da resposta.
  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    late final http.Response response;
    try {
      response = await http
          .post(
            Uri.parse('https://guiaturismo.onrender.com$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const AuthServiceException(
        'A API demorou para responder. Tente novamente.',
      );
    } on http.ClientException {
      throw const AuthServiceException(
        'Não foi possível conectar à API. Verifique sua conexão.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AuthServiceException(
          'A API recusou a autenticação (${response.statusCode}).',
        );
      }
      throw const AuthServiceException('A API retornou uma resposta inválida.');
    }

    if (decoded is! Map) {
      throw const AuthServiceException('A API retornou uma resposta inválida.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = decoded['message'];
      throw AuthServiceException(
        message is String && message.trim().isNotEmpty
            ? message
            : 'A API recusou a autenticação (${response.statusCode}).',
      );
    }

    final data = decoded['data'];
    if (data is! Map) {
      throw const AuthServiceException(
        'A API não retornou os dados da sessão esperados.',
      );
    }
    return Map<String, dynamic>.from(data);
  }
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message);

  final String message;
}
