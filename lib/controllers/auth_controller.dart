import 'package:app_turismo/services/auth_service.dart';
import 'package:app_turismo/services/session_service.dart';
import 'package:app_turismo/services/google_auth_service.dart';
import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  int idLogado = 0;
  bool carregando = false;
  String erro = '';

  /// Autentica com e-mail e senha e salva a sessão da API.
  Future<bool> autenticarUsuario(String email, String senha) async {
    carregando = true;
    erro = '';
    notifyListeners();
    try {
      final Map dados = await AuthService().autenticar(email, senha);
      final String? token = dados['token'];
      if (token == null) {
        erro = 'Login ou senha inválidos!';
        return false;
      }
      await _salvarSessao(dados);
      return true;
    } catch (e) {
      erro = 'Erro: ${e.toString()}';
      return false;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Encerra as sessões da API e do Firebase/Google.
  Future<void> deslogarUsuario() async {
    await SessionService().logout();
    try {
      await GoogleAuthService().deslogar();
    } catch (_) {
      // A sessão da API já foi removida; falha no provedor não deve restaurá-la.
    }
  }

  /// Autentica no Google/Firebase e tenta iniciar sessão na API.
  Future<bool> autenticarComGoogle() async {
    carregando = true;
    erro = '';
    notifyListeners();

    final googleAuthService = GoogleAuthService();
    try {
      final firebaseIdToken = await googleAuthService.obterFirebaseIdToken();
      final dados = await AuthService().autenticarComGoogle(firebaseIdToken);
      await _salvarSessao(dados);
      return true;
    } on GoogleLoginCancelledException {
      erro = '';
      return false;
    } on AuthServiceException catch (error) {
      erro = error.message;
      await _limparSessaoGoogle(googleAuthService);
      return false;
    } on GoogleLoginException catch (error) {
      erro = error.message;
      await _limparSessaoGoogle(googleAuthService);
      return false;
    } catch (_) {
      erro = 'Não foi possível concluir o login com Google. Tente novamente.';
      await _limparSessaoGoogle(googleAuthService);
      return false;
    } finally {
      carregando = false;
      notifyListeners();
    }
  }

  /// Valida e persiste o JWT e o perfil retornados pela API.
  Future<void> _salvarSessao(Map dados) async {
    final token = dados['token'];
    final usuario = dados['usuario'];
    if (token is! String || token.trim().isEmpty || usuario is! Map) {
      throw const AuthServiceException(
        'A API não retornou o JWT e os dados de usuário esperados.',
      );
    }

    final usuarioMap = Map<String, dynamic>.from(usuario);
    if (usuarioMap['email'] is! String || usuarioMap['nome'] is! String) {
      throw const AuthServiceException(
        'A API retornou dados de usuário incompletos.',
      );
    }

    await SessionService().salvarToken(token);
    await SessionService().salvarUsuario(usuarioMap);
    idLogado = (usuarioMap['id'] as num?)?.toInt() ?? 0;
  }

  /// Tenta limpar a sessão do provedor sem ocultar o erro original.
  Future<void> _limparSessaoGoogle(GoogleAuthService service) async {
    try {
      await service.deslogar();
    } catch (_) {
      // A falha de limpeza não deve substituir a mensagem do erro original.
    }
  }
}
