import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AcessoScreen extends StatefulWidget {
  const AcessoScreen({super.key});

  @override
  State<AcessoScreen> createState() => _AcessoScreenState();
}

class _AcessoScreenState extends State<AcessoScreen> {
  /// Monta a tela de acesso e o controle do tema.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Acesso"),
        actions: [
          Consumer<ThemeController>(
            builder: (context, themeController, child) {
              return IconButton(
                onPressed: themeController.alterarTema,
                icon: Icon(themeController.iconeAtual),
              );
            },
          ),
        ],
      ),
    );
  }
}
