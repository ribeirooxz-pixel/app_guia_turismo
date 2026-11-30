import 'package:flutter/material.dart';
import 'package:app_turismo/controllers/theme_controller.dart';
import 'package:app_turismo/controllers/auth_controller.dart';
import 'package:provider/provider.dart';
import 'package:app_turismo/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();

  /// Executa o login convencional e abre a tela inicial no sucesso.
  Future<void> _fazerLogin() async {
    final sucesso = await context.read<AuthController>().autenticarUsuario(
      _emailController.text.trim(),
      _senhaController.text,
    );
    if (!mounted) return;
    if (sucesso) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } else {
      final erro = context.read<AuthController>().erro;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(erro.isEmpty ? 'Não foi possível entrar.' : erro),
        ),
      );
    }
  }

  /// Executa a tentativa de login Google e trata seu resultado visual.
  Future<void> _entrarComGoogle() async {
    final authController = context.read<AuthController>();
    final sucesso = await authController.autenticarComGoogle();
    if (!mounted) return;

    if (sucesso) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
      return;
    }

    if (authController.erro.isNotEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(authController.erro)));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Login"),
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
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Guia Turístico"),
            const SizedBox(height: 32),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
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
                onPressed: context.watch<AuthController>().carregando
                    ? null
                    : _fazerLogin,
                child: const Text("Entrar"),
              ),
            ),
            const SizedBox(height: 16),
            const Text('ou'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: context.watch<AuthController>().carregando
                    ? null
                    : _entrarComGoogle,
                icon: const Icon(Icons.g_mobiledata),
                label: const Text('Continuar com Google'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
