// lib/login_page.dart

import 'package:flutter/material.dart';
import 'cadastro_page.dart';
import 'dashboard_page.dart';
import 'services/api_service.dart' show ApiException;
import 'global.dart';
import './services/usuario_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  bool _isLoading = false;
  final UsuarioService _usuarioService = UsuarioService();

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    // Guardados antes do await: depois dele o context pode já não ser válido.
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();
    // Sem trim na senha: o cadastro também grava a senha exatamente como foi digitada.
    final senha = _senhaController.text;

    try {
      // Uma única chamada: a API devolve o token e os dados do usuário.
      final usuario = await _usuarioService.loginUsuario(email, senha);

      navigator.pushReplacement(
        MaterialPageRoute(
          builder: (context) => DashboardPage(usuario: usuario),
        ),
      );
    } on ApiException catch (erro) {
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- Widgets de UI (os mesmos do tutorial anterior) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Global.branco,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 80),
            _buildLogo(), // Agora este método terá a logo e o slogan
            const SizedBox(height: 50),
            _buildEmailField(),
            const SizedBox(height: 20),
            _buildPasswordField(),
            const SizedBox(height: 40),
            _buildLoginButton(context),
            const SizedBox(height: 20),
            _buildSignUpLink(),
          ],
        ),
      ),
    );
  }

  // Implementação do widget de logo e slogan
  Widget _buildLogo() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Text(
          'Momentum',
          style: TextStyle(
            fontSize: 64,
            fontWeight: FontWeight.bold,
            color: Global.roxoEscuro,
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Organize seu tempo',
          style: TextStyle(
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: Global.roxoClaro,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    // Define a cor da borda que será usada em ambos os estados
    const bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Global.roxoEscuro, width: 2),
    );

    return TextField(
      controller: _emailController,
      decoration: InputDecoration(
        labelText: 'Email',
        hintText: 'Digite seu email',
        prefixIcon: const Icon(Icons.email, color: Global.roxoEscuro),
        filled: true,
        fillColor: Global.branco,
        // Borda quando o campo está habilitado (sem foco)
        enabledBorder: bordaPadrao,
        // Borda quando o campo está com foco
        focusedBorder: bordaPadrao,
      ),
    );
  }

  Widget _buildPasswordField() {
    const bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Global.roxoEscuro, width: 2),
    );
    return TextField(
      controller: _senhaController,
      decoration: InputDecoration(
        labelText: 'Senha',
        hintText: 'Digite sua senha',
        prefixIcon: const Icon(Icons.lock, color: Global.roxoEscuro),
        filled: true,
        fillColor: Global.branco,
        // Borda quando o campo está habilitado (sem foco)
        enabledBorder: bordaPadrao,
        // Borda quando o campo está com foco
        focusedBorder: bordaPadrao,
      ),
    );
  }

  Widget _buildLoginButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Global.roxoEscuro,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: _isLoading ? null : _handleLogin,
      child: _isLoading
          ? const CircularProgressIndicator(color: Global.branco)
          : const Text(
              'Entrar',
              style: TextStyle(fontSize: 18, color: Global.branco),
            ),
    );
  }

  Widget _buildSignUpLink() {
    return TextButton(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => CadastroPage()),
        );
      },
      child: const Text(
        'Ainda não tem uma conta? Cadastre-se.',
        style: TextStyle(color: Global.roxoClaro),
      ),
    );
  }
}
