// lib/login_page.dart

import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'services/api_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController(text: 'cc24587@g.unicamp.br');
  final TextEditingController _senhaController = TextEditingController(text: 'euseisuasenha');
  bool _isLoading = false;
  
  /*final TextEditingController _emailController = TextEditingController();
  final TextEditingController _senhaController = TextEditingController();
  bool _isLoading = false;*/

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text;
    final senha = _senhaController.text;

    final usuario = await loginUsuario(email, senha);

    if (usuario != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => DashboardPage(usuario: usuario)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Email ou senha inválidos. Tente novamente.'),
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  // --- Widgets de UI (os mesmos do tutorial anterior) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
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
            color: Color.fromRGBO(69, 65, 119, 100),
            letterSpacing: 2.0,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Organize seu tempo',
          style: TextStyle(
            fontSize: 18,
            fontStyle: FontStyle.italic,
            color: Color.fromRGBO(123, 115, 235, 100),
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
    borderSide: BorderSide(
      color: Color.fromRGBO(69, 65, 119, 1.0),
      width: 2,
    ),
  );

  return TextField(
    controller: _emailController,
    decoration: InputDecoration(
      labelText: 'Email',
      hintText: 'Digite seu email',
      prefixIcon: const Icon(Icons.email,color: Color.fromRGBO(69, 65, 119, 1.0),),
      filled: true,
      fillColor: const Color(0xFFF0F0F0),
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
    borderSide: BorderSide(
      color: Color.fromRGBO(69, 65, 119, 1.0),
      width: 2,
    ),
  );
    return TextField(
      controller: _senhaController,
      decoration: InputDecoration(
      labelText: 'Senha',
      hintText: 'Digite sua senha',
      prefixIcon: const Icon(Icons.lock, color: Color.fromRGBO(69, 65, 119, 1.0),),
      filled: true,
      fillColor: const Color(0xFFF0F0F0),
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
        backgroundColor: Color.fromRGBO(69, 65, 119, 1.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        minimumSize: const Size(double.infinity, 50),
      ),
      onPressed: _isLoading ? null : _handleLogin,
      child: _isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text(
              'Entrar',
              style: TextStyle(fontSize: 18, color: Colors.white),
            ),
    );
  }

  Widget _buildSignUpLink() {
    return TextButton(
      onPressed: () {
        // Implementar a navegação para a tela de cadastro
      },
      child: const Text(
        'Ainda não tem uma conta? Cadastre-se.',
        style: TextStyle(color: Color.fromRGBO(123, 115, 235, 1.0)),
      ),
    );
  }
}