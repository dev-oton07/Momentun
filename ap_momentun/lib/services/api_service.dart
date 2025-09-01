// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

// ATENÇÃO: Verifique o endereço da sua API!
// - Emulador Android: http://10.0.2.2:3000
// - Emulador iOS: http://localhost:3000
// - Aparelho físico: IP da sua máquina (ex: http://192.168.1.10:3000)
const String _apiUrl = 'http://177.220.18.11:3000'; // Adicionei a porta 3000

/// --------------------- Modelos de Dados --------------------- ///

/// Modelo para a tabela 'Usuario'
class Usuario {
  final int idUsuario;
  final String nome;
  final String email;
  final String senha;

  Usuario({
    required this.idUsuario,
    required this.nome,
    required this.email,
    required this.senha,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['ID_Usuario'] as int,
      nome: json['Nome'] as String,
      email: json['Email'] as String,
      senha: json['Senha'] as String,
    );
  }
}

/// Modelo para a tabela 'ToDo'
class ToDoTask {
  final int idTarefa;
  final int idUsuario;
  final String? idTipo;
  final String titulo;
  final String? descricao;
  final String? dificuldade;

  ToDoTask({
    required this.idTarefa,
    required this.idUsuario,
    this.idTipo,
    required this.titulo,
    this.descricao,
    this.dificuldade,
  });

  factory ToDoTask.fromJson(Map<String, dynamic> json) {
    return ToDoTask(
      idTarefa: json['ID_Tarefa'] as int,
      idUsuario: json['ID_Usuario'] as int,
      idTipo: json['ID_Tipo']?.toString(), 
      titulo: json['Titulo'] as String,
      descricao: json['Descricao']?.toString(),
      dificuldade: json['Dificuldade']?.toString(), // Corrigido para "Dificuldade"
    );
  }
}

/// --------------------- Funções da API --------------------- ///

/// Função para logar um usuário usando a rota GET da API.
/// IMPORTANTE: Usar GET para login não é seguro, pois a senha
/// fica visível na URL. Apenas para fins de estudo.
Future<Usuario?> loginUsuario(String email, String senha) async {
  try {
    // Constrói a URL com os parâmetros de consulta (query parameters)
    final url = Uri.parse('$_apiUrl/login?Email=$email&Senha=$senha');

    // Faz a requisição GET
    final response = await http.get(url);

    // Verifica o código de status da resposta
    if (response.statusCode == 200) {
      // Login bem-sucedido. A API retorna um único objeto JSON.
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      return Usuario.fromJson(jsonResponse);
    } else if (response.statusCode == 401) {
      // Credenciais inválidas, conforme definido na sua API
      print('Erro de login: Credenciais inválidas.');
      return null;
    } else {
      // Outro erro HTTP
      print('Erro ao tentar logar: ${response.statusCode}');
      return null;
    }
  } catch (e) {
    // Erro de rede ou outro problema
    print('Erro de conexão: $e');
    return null;
  }
}

/// Função para buscar todas as tarefas pendentes (To Do).
Future<List<ToDoTask>> fetchToDoTasks() async {
  try {
    final response = await http.get(Uri.parse('$_apiUrl/todo'));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ToDoTask.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar as tarefas ToDo: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Erro de conexão: $e');
  }
}
