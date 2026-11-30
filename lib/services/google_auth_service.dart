import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../firebase_options.dart';

class GoogleLoginCancelledException implements Exception {}

class GoogleLoginException implements Exception {
  const GoogleLoginException(this.message);

  final String message;
}

class GoogleAuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _initializacaoGoogle;

  /// Autentica no Google/Firebase e retorna o Firebase ID Token.
  Future<String> obterFirebaseIdToken() async {
    try {
      late final UserCredential credencialFirebase;

      if (kIsWeb) {
        credencialFirebase = await FirebaseAuth.instance.signInWithPopup(
          GoogleAuthProvider(),
        );
      } else if (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS) {
        final inicializacao = _initializacaoGoogle ??= _googleSignIn.initialize(
          clientId: defaultTargetPlatform == TargetPlatform.iOS
              ? DefaultFirebaseOptions.ios.iosClientId
              : null,
        );
        await inicializacao;

        final contaGoogle = await _googleSignIn.authenticate();
        final googleIdToken = contaGoogle.authentication.idToken;
        if (googleIdToken == null || googleIdToken.isEmpty) {
          throw const GoogleLoginException(
            'O Google não retornou o token de autenticação.',
          );
        }

        final credencial = GoogleAuthProvider.credential(
          idToken: googleIdToken,
        );
        credencialFirebase = await FirebaseAuth.instance.signInWithCredential(
          credencial,
        );
      } else {
        throw const GoogleLoginException(
          'O login com Google está configurado para Android, iOS e web.',
        );
      }

      final usuario = credencialFirebase.user;
      if (usuario == null) {
        throw const GoogleLoginException(
          'O Firebase não retornou o usuário autenticado.',
        );
      }

      final firebaseIdToken = await usuario.getIdToken();
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw const GoogleLoginException(
          'Não foi possível obter o Firebase ID Token.',
        );
      }
      return firebaseIdToken;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw GoogleLoginCancelledException();
      }
      throw GoogleLoginException(
        error.description?.trim().isNotEmpty == true
            ? error.description!
            : 'Não foi possível autenticar com o Google.',
      );
    } on FirebaseAuthException catch (error) {
      if (error.code == 'popup-closed-by-user' ||
          error.code == 'cancelled-popup-request') {
        throw GoogleLoginCancelledException();
      }
      throw GoogleLoginException(
        error.code == 'network-request-failed'
            ? 'Verifique sua conexão e tente novamente.'
            : 'O Firebase não conseguiu concluir a autenticação Google.',
      );
    }
  }

  /// Encerra as sessões locais do Firebase e do Google.
  Future<void> deslogar() async {
    await FirebaseAuth.instance.signOut();
    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }
}
