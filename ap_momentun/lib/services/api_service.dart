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

Future<Usuario?> loginUsuario(String email, String senha) async {
  final url = Uri.parse('$_apiUrl/usuario/login');
  final response = await http.post(
    url,
    headers: {"Content-Type": "application/json"},
    body: jsonEncode({"email": email, "senha": senha}),
  );
  if (response.statusCode == 200) {
    print("Login OK: ${response.body}");
    Map<int, dynamic>? id = await getId(email);
    if (id == null) {
      return null;
    }
    return getUsuario(id);
  } else if (response.statusCode == 400) {
    print('Erro de login: Credenciais inválidas.');
    return null;
  } else {
    print('Erro ao tentar logar: ${response.statusCode}');
    return null;
  }
}

Future<Map<int, dynamic>?> getId(String email) async {
  final url = Uri.parse('$_apiUrl/usuarioEmail/{$email}');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );
  if (response.statusCode == 200) {
    final Map<int, dynamic> jsonResponse = json.decode(response.body);
    return jsonResponse;
  } else if (response.statusCode == 400) {
    print('Erro de login: Email invalido.');
    return null;
  } else {
    print('Erro ao tentar logar: ${response.statusCode}');
    return null;
  }
}

Future<Usuario?> getUsuario(Map<int, dynamic>? id) async {
  final url = Uri.parse('$_apiUrl/usuario/{$id}');
  final response = await http.get(
    url,
    headers: {"Content-Type": "application/json"},
  );
  if (response.statusCode == 200) {
    final Usuario jsonResponse = json.decode(response.body);
    return jsonResponse;
  } else if (response.statusCode == 400) {
    print('Erro de login: Id invalido.');
    return null;
  } else {
    print('Erro ao tentar logar: ${response.statusCode}');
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
