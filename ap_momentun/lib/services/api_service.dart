import 'dart:convert';
import 'package:http/http.dart' as http;
import '../objects/obj_todo.dart';
import '../objects/obj_usuario.dart';

const String _apiUrl = 'http://177.220.18.11:3000';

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

Future<List<ToDo>> fetchToDoTasks() async {
  try {
    final response = await http.get(Uri.parse('$_apiUrl/todo/3'));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ToDo.fromJson(json)).toList();
    } else {
      throw Exception(
        'Falha ao carregar as tarefas ToDo: ${response.statusCode}',
      );
    }
  } catch (e) {
    throw Exception('Erro de conexão: $e');
  }
}

Future<List<ToDo>> fetchDoneTasks() async {
  try {
    final response = await http.get(Uri.parse('$_apiUrl/done/3'));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => ToDo.fromJson(json)).toList();
    } else {
      throw Exception(
        'Falha ao carregar as tarefas ToDo: ${response.statusCode}',
      );
    }
  } catch (e) {
    throw Exception('Erro de conexão: $e');
  }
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

//FUNÇÕES GENÉRICAS
Future<Map<String, dynamic>> get(String endpoint) async {
  final url = Uri.parse('$_apiUrl/$endpoint');

  print('ApiService: Tentando GET em: $url');

  try {
    final response = await http.get(url);

    print('ApiService: Status Code recebido: ${response.statusCode}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      print(
        'ApiService ERRO: Falha na requisição. Status: ${response.statusCode}',
      );
      throw Exception(
        'Falha ao carregar dados. Status: ${response.statusCode}',
      );
    }
  } catch (e) {
    print('ApiService ERRO CRÍTICO: Ocorreu um erro de conexão: $e');
    throw Exception('Erro de conexão com o servidor: $e');
  }
}

Future<Map<String, dynamic>> post(
  String endpoint,
  Map<String, dynamic> data,
) async {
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
        print(response.body);
        return {'message': response.body};
      }
    } else {
      throw Exception('Falha ao enviar dados. Status: ${response.statusCode}');
    }
  } catch (e) {
    throw Exception('Erro de conexão ao enviar dados: $e');
  }
}

Future<Map<String, dynamic>> patch(
  String endpoint, {
  required Map<String, dynamic> body,
}) async {
  final url = Uri.parse('$_apiUrl/$endpoint');

  print('ApiService: Tentando PATCH em: $url');
  print('ApiService: Body enviado: $body');

  try {
    final response = await http.patch(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    print('ApiService: Status Code recebido: ${response.statusCode}');

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    } else {
      print(
        'ApiService ERRO: Falha no PATCH. Status: ${response.statusCode}, Body: ${response.body}',
      );
      throw Exception(
        'Falha ao atualizar dados. Status: ${response.statusCode}',
      );
    }
  } catch (e) {
    print('ApiService ERRO CRÍTICO no PATCH: $e');
    throw Exception('Erro de conexão no PATCH: $e');
  }
}
