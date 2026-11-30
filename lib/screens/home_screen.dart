import 'package:flutter/material.dart';
import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// Monta a tela inicial e os atalhos de navegação.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Turismo"),
        actions: [
          IconButton(
            tooltip: 'Abrir mapa',
            icon: const Icon(Icons.map_outlined),
            onPressed: () => Navigator.pushNamed(context, 'mapa'),
          ),
          Consumer<ThemeController>(
            builder: (context, themeController, child) {
              return IconButton(
                onPressed: () => themeController.alterarTema(),
                icon: Icon(themeController.iconeAtual),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [Text("Bem-vindo ao seu guia de turismo!"), const Spacer()],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.place),
        onPressed: () => Navigator.pushNamed(context, 'lugares'),
      ),
    );
  }
}
