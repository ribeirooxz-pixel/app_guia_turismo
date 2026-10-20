import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_turismo/controllers/camera_controller.dart';

class TelaCamera extends StatefulWidget {
  const TelaCamera({super.key});

  @override
  State<TelaCamera> createState() => _TelaCameraState();
}

class _TelaCameraState extends State<TelaCamera> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Usando a camera'),
      ),
      body: Consumer<CameraController>(
        builder: (context, cameraController, child) => ListView(
        padding: EdgeInsets.all(16),
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                ),
                width: double.infinity,
                height: 300,
                child: cameraController.carregando 
                ? CircularProgressIndicator() : cameraController.imagemSelecionada != null 
                ? Image.file(cameraController.imagemSelecionada!) 
                :Icon(Icons.image),
              ),
              Positioned(
                child: IconButton(
                onPressed: () => abrirModal(context, cameraController), 
                icon: Icon(Icons.camera_alt)),
              )
            ],
          )
        ],
      ),
      )
    );
  }
  
}

Future<void> abrirModal(BuildContext context, CameraController controller) async {
  await showModalBottomSheet(
    context: context, 
    builder: (context) => SizedBox(
      height: 200,
      child: Column(
        children: [
          ListTile(
            title: Text("Tirar foto"),
            leading: Icon(Icons.camera_alt),
            onTap: (){
              controller.tirarFoto();
              Navigator.pop(context);
            },
          ),
          ListTile(
            title: Text("Abrir galeria"),
            leading: Icon(Icons.photo_library),
            onTap: (){
              controller.pegarImagem();
              Navigator.pop(context);
            },
          )
        ],
      ),
    )
    );
}
