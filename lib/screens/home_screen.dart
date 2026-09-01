import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  //final VoidCallback alterarTema;
  //const HomeScreen({super.key, required this.alterarTema});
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
          Consumer<ThemeController>(builder: (context, themeController, child){
            return IconButton(onPressed: themeController.alternarTema, icon: Icon(themeController.iconeAtual));
          })
        ],//botão no canto superior direito do app
      ),
      body: Column(
        children: [
          Text("Bem-vindo a Barueri"),
          const Spacer(),
          ElevatedButton(
            onPressed: (){
              debugPrint("Botão clicado");
            },
            child: Text("acesse seu guia aqui"),
          ),
        ],
      ),
      // drawer: ,
      // endDrawer: ,
      // floatingActionButton: ,
      // bottomNavigationBar: ,

    );
  }
}