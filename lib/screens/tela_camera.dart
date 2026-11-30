import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_turismo/controllers/camera_controller.dart';

class TelaCamera extends StatefulWidget {
  const TelaCamera({super.key, required this.lugarId});

  final int lugarId;

  @override
  State<TelaCamera> createState() => _TelaCameraState();
}

class _TelaCameraState extends State<TelaCamera> {
  @override
  void initState() {
    super.initState();
    context.read<CameraController>().limparSelecao();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adicionar foto ao lugar')),
      body: Consumer<CameraController>(
        builder: (context, cameraController, child) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(color: Colors.blueGrey[50]),
                  width: double.infinity,
                  height: 300,
                  child: cameraController.imagemSelecionada != null
                      ? Image.file(
                          cameraController.imagemSelecionada!,
                          fit: BoxFit.contain,
                        )
                      : const Icon(Icons.image, size: 48),
                ),
                if (cameraController.carregando)
                  const CircularProgressIndicator(),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton(
                    onPressed: cameraController.carregando
                        ? null
                        : () => abrirModal(context, cameraController),
                    icon: const Icon(Icons.camera_alt),
                    tooltip: 'Tirar foto ou escolher da galeria',
                  ),
                ),
              ],
            ),
            if (cameraController.erro.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                cameraController.erro,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed:
                  cameraController.carregando ||
                      cameraController.imagemSelecionada == null
                  ? null
                  : () async {
                      final sucesso = await cameraController.enviarFoto(
                        widget.lugarId,
                      );
                      if (!context.mounted) return;
                      if (sucesso) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Foto adicionada ao lugar.'),
                          ),
                        );
                        Navigator.pop(context, true);
                      }
                    },
              icon: const Icon(Icons.upload),
              label: const Text('Enviar foto'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Apresenta as opções de câmera e galeria.
Future<void> abrirModal(
  BuildContext context,
  CameraController controller,
) async {
  await showModalBottomSheet(
    context: context,
    builder: (context) => SizedBox(
      height: 120,
      child: Column(
        children: [
          ListTile(
            title: const Text('Tirar foto'),
            leading: const Icon(Icons.camera_alt),
            onTap: () {
              Navigator.pop(context);
              controller.tirarFoto();
            },
          ),
          ListTile(
            title: const Text('Abrir galeria'),
            leading: const Icon(Icons.photo_library),
            onTap: () {
              Navigator.pop(context);
              controller.pegarImagem();
            },
          ),
        ],
      ),
    ),
  );
}
