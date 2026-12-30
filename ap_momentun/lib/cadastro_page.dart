import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'login_page.dart';
import 'global.dart';

class CadastroPage extends StatefulWidget {
  const CadastroPage({super.key});

  @override
  State<CadastroPage> createState() => _CadastroPageState();
}

class _CadastroPageState extends State<CadastroPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController nomeCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController senhaCtrl;
  late final TextEditingController confirmaCtrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    nomeCtrl = TextEditingController();
    emailCtrl = TextEditingController();
    senhaCtrl = TextEditingController();
    confirmaCtrl = TextEditingController();
  }

  @override
  void dispose() {
    nomeCtrl.dispose();
    emailCtrl.dispose();
    senhaCtrl.dispose();
    confirmaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formKey.currentState!.validate()) return;

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() => _isLoading = true);

    try {
      await cadastrarUsuario(
        nomeCtrl.text.trim(),
        emailCtrl.text.trim(),
        senhaCtrl.text,
      );

      if (!mounted) return;

      scaffoldMessenger.showSnackBar(
        const SnackBar(content: Text("Cadastro realizado com sucesso!")),
      );
      // Esta tela substituiu o login (pushReplacement), então não há rota anterior
      // para voltar com pop(): abrimos o login de novo.
      navigator.pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginPage()),
      );
    } on ApiException catch (erro) {
      if (!mounted) return;
      // Mostra o motivo real informado pela API (ex.: "E-mail já cadastrado").
      scaffoldMessenger.showSnackBar(SnackBar(content: Text(erro.message)));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const bordaPadrao = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: Global.roxoEscuro, width: 2),
    );

    return Scaffold(
      backgroundColor: Global.branco,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),
                  const Text("Momentum", textAlign: TextAlign.center, style: TextStyle(color: Global.roxoEscuro, fontSize: 64, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
                  const SizedBox(height: 10),
                  const Text("Organize seu tempo", textAlign: TextAlign.center, style: TextStyle(color: Global.roxoClaro, fontSize: 18, fontStyle: FontStyle.italic)),
                  const SizedBox(height: 48),
                  TextFormField(
                    controller: nomeCtrl,
                    decoration: const InputDecoration(labelText: "Nome", prefixIcon: Icon(Icons.person, color: Global.roxoEscuro), filled: true, fillColor: Global.branco, enabledBorder: bordaPadrao, focusedBorder: bordaPadrao),
                    validator: (v) => (v == null || v.trim().isEmpty) ? "Informe o nome" : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email", prefixIcon: Icon(Icons.email, color: Global.roxoEscuro), filled: true, fillColor: Global.branco, enabledBorder: bordaPadrao, focusedBorder: bordaPadrao),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return "Informe o email";
                      if (!RegExp(r"^[\w.-]+@([\w-]+\.)+[\w-]{2,}$").hasMatch(v)) return "Email inválido";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: senhaCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Senha", prefixIcon: Icon(Icons.lock, color: Global.roxoEscuro), filled: true, fillColor: Global.branco, enabledBorder: bordaPadrao, focusedBorder: bordaPadrao),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Informe a senha";
                      if (v.length < 6) return "A senha precisa ter no mínimo 6 caracteres";
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: confirmaCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: "Confirme sua senha", prefixIcon: Icon(Icons.lock_outline, color: Global.roxoEscuro), filled: true, fillColor: Global.branco, enabledBorder: bordaPadrao, focusedBorder: bordaPadrao),
                    validator: (v) {
                      if (v == null || v.isEmpty) return "Confirme a senha";
                      if (v != senhaCtrl.text) return "As senhas não coincidem";
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _cadastrar,
                      style: ElevatedButton.styleFrom(backgroundColor: Global.roxoEscuro, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                      child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Cadastrar", style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoginPage(),
                    ),
                  ),
                    child: const Text("Já tenho uma conta", style: TextStyle(color: Global.roxoClaro)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}