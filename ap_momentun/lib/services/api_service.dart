import 'dart:convert';
import 'package:http/http.dart' as http;
import '../objects/obj_todo.dart';
import '../objects/obj_usuario.dart';

const String _apiUrl = 'http://177.220.18.13:3000';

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

Future<bool> criarTarefa(Map<String, dynamic> body) async {
  final url = Uri.parse('$_apiUrl/todo');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      print("✅ Tarefa criada com sucesso!");
      return true;
    } else {
      print("❌ Erro ao criar tarefa: ${response.statusCode} - ${response.body}");
      return false;
    }
  } catch (e) {
    print("⚠️ Erro de conexão ao criar tarefa: $e");
    return false;
  }
}

Future<List<ToDo>> fetchToDoTasks(int idUsuario) async {
  final response = await get('todo/$idUsuario');
  final List<dynamic> data = response['recordset'] ?? [];
  return data.map((json) => ToDo.fromJson(json)).toList();
}

Future<List<ToDo>> fetchDoneTasks(int idUsuario) async {
  final response = await get('done/$idUsuario');
  final List<dynamic> data = response['recordset'] ?? [];
  return data.map((json) => ToDo.fromJson(json)).toList();
}

Future<void> marcarTarefaComoConcluida(int idTarefa) async {
  final url = Uri.parse('$_apiUrl/todo/$idTarefa');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      // Sem body, pois sua API não precisa
    );

    if (response.statusCode == 200) {
      print('✅ Tarefa $idTarefa marcada como concluída!');
      print('Resposta: ${response.body}');
    } else {
      throw Exception(
          'Erro ao marcar tarefa. Status: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    throw Exception('❌ Erro ao conectar à API: $e');
  }
}

/// --------------------- Funções genéricas --------------------- ///

Future<Map<String, dynamic>> get(String endpoint) async {
  final url = Uri.parse('$_apiUrl/$endpoint');

  print('ApiService: GET em $url');

  try {
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception('Falha ao carregar dados. Status: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Erro de conexão com o servidor: $e');
  }
}

Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
  final url = Uri.parse('$_apiUrl/$endpoint');

  try {
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        return {'message': response.body};
      }
    } else {
      throw Exception('Falha ao enviar dados. Status: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Erro de conexão ao enviar dados: $e');
  }
}

Future<Map<String, dynamic>> patch(String endpoint, {required Map<String, dynamic> body}) async {
  final url = Uri.parse('$_apiUrl/$endpoint');

  try {
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      throw Exception(
          'Falha ao atualizar dados. Status: ${response.statusCode}, Body: ${response.body}');
    }
  } catch (e) {
    throw Exception('Erro de conexão no PATCH: $e');
  }
}
