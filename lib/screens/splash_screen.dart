import 'package:flutter/material.dart';
import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:app_turismo/controllers/lugares_controller.dart';
import 'package:app_turismo/controllers/favoritos_controller.dart';
import 'package:app_turismo/controllers/auth_controller.dart';
import 'package:app_turismo/controllers/camera_controller.dart';
import 'package:app_turismo/screens/login_screen.dart';
import 'package:app_turismo/screens/home_screen.dart';
import 'package:app_turismo/screens/lugares_screen.dart';
import 'package:app_turismo/screens/mapa_screen.dart';
import 'package:app_turismo/screens/tela_camera.dart';
import 'package:app_turismo/theme/app_theme.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  /// Configura os controllers, tema, rotas e tela inicial.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeController()),
        ChangeNotifierProvider(create: (context) => LugaresController()),
        ChangeNotifierProvider(create: (context) => FavoritosController()),
        ChangeNotifierProvider(create: (context) => AuthController()),
        ChangeNotifierProvider(create: (context) => CameraController()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeController.temaAtual,
            initialRoute: '/',
            routes: {
              '/': (context) => LoginScreen(),
              'home': (context) => HomeScreen(),
              'lugares': (context) => LugaresScreen(),
              'mapa': (context) => const MapaScreen(),
              'camera': (context) => TelaCamera(
                lugarId: ModalRoute.of(context)!.settings.arguments as int,
              ),
            },
          );
        },
      ),
    );
  }
}
