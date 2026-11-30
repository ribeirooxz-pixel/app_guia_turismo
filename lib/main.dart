import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app_turismo/screens/splash_screen.dart';
import 'firebase_options.dart';

// Inicializa o Firebase e inicia o aplicativo Flutter.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(SplashScreen());
}
