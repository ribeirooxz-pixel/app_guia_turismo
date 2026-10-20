import 'package:flutter/material.dart';
import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Barueri"),
        actions: [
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
        children: [
          Text("Bem-vindo a Barueri"),
          const Spacer(),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(context, 'lugares');
            },
            child: Text("acesse seu guia aqui"),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.place),
        onPressed: () => Navigator.pushNamed(context, 'lugares'),
      ),
    );
  }
}
