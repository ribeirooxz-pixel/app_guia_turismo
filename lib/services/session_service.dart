import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static String nome = '';
  static String email = '';

  /// Lê e atualiza o nome salvo da sessão.
  Future<String> pegarNome() async {
    final prefs = await SharedPreferences.getInstance();
    nome = prefs.getString('nome') ?? '';
    return nome;
  }

  /// Lê e atualiza o e-mail salvo da sessão.
  Future<String> pegarEmail() async {
    final prefs = await SharedPreferences.getInstance();
    email = prefs.getString('email') ?? '';
    return email;
  }

  /// Persiste o JWT da API.
  Future<void> salvarToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  /// Retorna o JWT salvo ou null quando não há sessão.
  Future<String?> pegarToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  /// Remove os dados locais da sessão.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    await prefs.remove('email');
    await prefs.remove('nome');
  }

  /// Persiste o nome e e-mail retornados pela API.
  Future<void> salvarUsuario(Map user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('email', user['email']);
    await prefs.setString('nome', user['nome']);
  }
}
