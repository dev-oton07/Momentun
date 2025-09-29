// lib/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;

const String _apiUrl = 'http://177.220.18.11:3000';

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
      dificuldade: json['Dificuldade']
          ?.toString(), // Corrigido para "Dificuldade"
    );
  }
}

/// --------------------- Funções da API --------------------- ///

Future<bool> cadastrarUsuario(String nome, String email, String senha) async {
  final url = Uri.parse('$_apiUrl/usuario/registro');

  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({
      "nome": nome,
      "email": email,
      "senha": senha,
      "foto": "",
      "public_id": "app_flutter",
    }),
  );

  if (response.statusCode == 200) {
    print("Cadastro OK: ${response.body}");
    return true;
  } else {
    print("Erro no cadastro: ${response.body}");
    return false;
  }
}
//aplicacao.get("/usuario/login", obj_UsuarioController.buscaUsuarioPorId());

Future<Usuario?> loginUsuario(String email, String senha) async {
  try {
    final url = Uri.parse('$_apiUrl/usuario/login');
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
      "email": email,
      "senha": senha}),
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonResponse = json.decode(response.body);
      return Usuario.fromJson(jsonResponse);
    } else if (response.statusCode == 401) {
      print('Erro de login: Credenciais inválidas.');
      return null;
    } else {
      print('Erro ao tentar logar: ${response.statusCode}');
      return null;
    }
  } catch (e) {
    print('Erro de conexão: $e');
    return null;
  }
}

Future<List<ToDoTask>> fetchToDoTasks() async {
  try {
    final response = await http.get(Uri.parse('$_apiUrl/todo'));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ToDoTask.fromJson(json)).toList();
    } else {
      throw Exception(
        'Falha ao carregar as tarefas ToDo: ${response.statusCode}',
      );
    }
  } catch (e) {
    throw Exception('Erro de conexão: $e');
  }
}

Future<List<ToDoTask>> fetchDoneTasks() async {
  try {
    final response = await http.get(Uri.parse('$_apiUrl/done'));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ToDoTask.fromJson(json)).toList();
    } else {
      throw Exception(
        'Falha ao carregar as tarefas ToDo: ${response.statusCode}',
      );
    }
  } catch (e) {
    throw Exception('Erro de conexão: $e');
  }
}
