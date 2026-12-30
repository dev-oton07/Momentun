// lib/main.dart
import 'package:flutter/material.dart';
import 'login_page.dart';
import 'services/api_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

void main() {
  // Quando a API recusa o token (expirado ou inválido), volta para a tela de login.
  aoSessaoExpirar = () {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (rota) => false,
    );
    messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('Sessão expirada. Entre novamente.')),
    );
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Momentum App',
      theme: ThemeData(
        // Tema visual do app para seguir o design da imagem
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.black),
          titleTextStyle: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home:
          const LoginPage(), // Define a tela de login como a tela inicial do aplicativo
    );
  }
}
