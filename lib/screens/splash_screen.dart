import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:app_turismo/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:app_turismo/screens/home_screen.dart';
import 'package:app_turismo/theme/app_theme.dart';
import 'package:provider/provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  ThemeMode temaAtual = ThemeMode.light;

  void alterarTema(){
    setState(() {
      temaAtual = temaAtual == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeController()),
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
              '/home': (context) => const HomeScreen(),
            },
          );
        },
      ),
    );
  }
}