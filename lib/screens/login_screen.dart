import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'package:http/http.dart' as http

class LoginScreen extends StatefulWidget {
  final VoidCallback alterarTema;

  const LoginScreen({super.key, required this.alterarTema});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  bool ver = true;
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();



  void _fazerLogin() {
    String url = "https://api.liliaborges.com.br/api/";
    
    String email = _emailController.text;
    String senha = _senhaController.text;

    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({ "email": email, "password": senha}),
    );

    debugPrint(response.body);
    if(response.statusCode == 200) {
    Navigator.pushNamed(
      context,
      "/home"
    );
    } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text
      ("Login ou senha inválidos")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
        actions: [
          IconButton(
            onPressed: () => widget.alterarTema(),
            icon: const Icon(Icons.dark_mode),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Guia Turístico Barueri"),
            const SizedBox(height: 32),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: "E-mail",
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _senhaController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Senha",
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _fazerLogin,
                child: const Text("Entrar"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}