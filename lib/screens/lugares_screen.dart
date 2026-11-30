import 'package:app_turismo/controllers/favoritos_controller.dart';
import 'package:flutter/material.dart';
import 'package:app_turismo/controllers/lugares_controller.dart';
import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:app_turismo/screens/tela_camera.dart';
import 'package:provider/provider.dart';

class LugaresScreen extends StatefulWidget {
  const LugaresScreen({super.key});

  @override
  State<LugaresScreen> createState() => _LugaresScreenState();
}

class _LugaresScreenState extends State<LugaresScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<FavoritosController>().listarFavoritos();
    });
  }

  /// Monta a lista de lugares e as ações disponíveis para cada item.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Lugares Turisticos"),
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
      body: Consumer<LugaresController>(
        builder: (context, lugarController, child) {
          if (lugarController.carregando) {
            return Center(child: CircularProgressIndicator());
          }
          if (lugarController.erro != '') {
            return Center(child: Text(lugarController.erro!));
          }
          if (lugarController.lugares.isEmpty) {
            return Center(child: Text("Não há lugares para exibir!"));
          }
          return ListView.builder(
            itemCount: lugarController.lugares.length,
            itemBuilder: (context, index) {
              final lugar = lugarController.lugares[index];
              return Card(
                child: ListTile(
                  title: Text(lugar.nome),
                  subtitle: Text(lugar.descricao),
                  leading: const CircleAvatar(child: Icon(Icons.place)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Adicionar foto ao lugar',
                        icon: const Icon(Icons.add_a_photo),
                        onPressed: lugar.id == null
                            ? null
                            : () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TelaCamera(lugarId: lugar.id!),
                                ),
                              ),
                      ),
                      Consumer<FavoritosController>(
                        builder: (context, favoritos, child) => IconButton(
                          icon: Icon(
                            favoritos.isFavorito(lugar.id ?? -1)
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: favoritos.isFavorito(lugar.id ?? -1)
                                ? Colors.red
                                : Colors.grey,
                          ),
                          onPressed: lugar.id == null
                              ? null
                              : () => favoritos.alternarFavorito(lugar),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
