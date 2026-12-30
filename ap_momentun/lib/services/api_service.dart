import 'dart:convert';
import 'package:http/http.dart' as http;
import '../objects/obj_todo.dart';

/// Endereço base da API Momentum. Por padrão aponta para a máquina local.
/// Para outro endereço, informe ao executar:
///   flutter run --dart-define=API_URL=http://10.0.2.2:3000      (emulador Android)
///   flutter run --dart-define=API_URL=http://192.168.0.10:3000  (celular na mesma rede)
const String apiUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://localhost:3000');

/// Serviço externo usado para enviar a foto de perfil (não faz parte deste repositório).
const String cloudinaryProxyUrl = String.fromEnvironment(
  'CLOUDINARY_PROXY_URL',
  defaultValue: 'https://api-cloudinary.vercel.app',
);

/// Erro de comunicação com a API. [message] já é um texto que pode ser mostrado ao usuário.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

/// Início (inclusive) e fim (exclusive) de um intervalo de datas.
class IntervaloDeDatas {
  final DateTime inicio;
  final DateTime fim;

  const IntervaloDeDatas(this.inicio, this.fim);
}

/// Intervalo que cobre o dia local de [dia]: da meia-noite até a meia-noite seguinte.
IntervaloDeDatas intervaloDoDia(DateTime dia) {
  return IntervaloDeDatas(
    DateTime(dia.year, dia.month, dia.day),
    DateTime(dia.year, dia.month, dia.day + 1),
  );
}

/// --------------------- Estado da sessão --------------------- ///

http.Client _cliente = http.Client();

/// Token JWT do usuário logado. Fica só em memória: ao fechar o app, é preciso entrar de novo.
String? _token;

/// Chamada quando a API recusa o token (expirado ou inválido). O app usa para voltar ao login.
void Function()? aoSessaoExpirar;

/// Troca o cliente HTTP (usado nos testes para simular a API).
void definirClienteHttp(http.Client cliente) {
  _cliente = cliente;
}

void definirToken(String? token) {
  _token = token;
}

/// --------------------- Funções da API --------------------- ///

Future<void> cadastrarUsuario(String nome, String email, String senha) async {
  await post(
    'usuario/registro',
    {
      'nome': nome,
      'email': email,
      'senha': senha,
      'foto': '',
      'publicId': 'app_flutter',
    },
    autenticada: false,
  );
}

/// Tarefas pendentes do usuário que vencem em [dia]. O filtro é feito pela API,
/// que recebe o início e o fim do dia local convertidos para UTC.
Future<List<ToDo>> fetchToDoTasks(int idUsuario, {required DateTime dia}) async {
  final intervalo = intervaloDoDia(dia);
  final dados = await get(
    'todo/$idUsuario',
    consulta: {
      'de': intervalo.inicio.toUtc().toIso8601String(),
      'ate': intervalo.fim.toUtc().toIso8601String(),
    },
  ) as List<dynamic>;

  return dados.map((json) => ToDo.fromJson(json as Map<String, dynamic>)).toList();
}

Future<List<ToDo>> fetchDoneTasks(int idUsuario) async {
  final dados = await get('done/$idUsuario') as List<dynamic>;
  return dados.map((json) => ToDo.fromJson(json as Map<String, dynamic>)).toList();
}

/// Cria uma tarefa para o usuário logado (a API pega o usuário do token).
Future<void> criarTarefa({
  required String titulo,
  required String descricao,
  required DateTime dataValidade,
  int idTipo = 1,
  int dificuldade = 1,
}) async {
  await post('todo', {
    'idTipo': idTipo,
    'titulo': titulo,
    'descricao': descricao,
    'dificuldade': dificuldade,
    // A API exige data com fuso: enviamos em UTC.
    'dataValidade': dataValidade.toUtc().toIso8601String(),
  });
}

Future<void> marcarTarefaComoConcluida(int idTarefa) async {
  await post('todo/$idTarefa', {});
}

/// --------------------- Funções genéricas --------------------- ///

Future<dynamic> get(String endpoint, {Map<String, String>? consulta}) {
  return _requisitar('GET', endpoint, consulta: consulta);
}

/// [autenticada] é false só no cadastro e no login, que ainda não têm token.
Future<dynamic> post(
  String endpoint,
  Map<String, dynamic> data, {
  bool autenticada = true,
}) {
  return _requisitar('POST', endpoint, corpo: data, autenticada: autenticada);
}

Future<dynamic> patch(String endpoint, {required Map<String, dynamic> body}) {
  return _requisitar('PATCH', endpoint, corpo: body);
}

/// Faz a requisição, adiciona o token e converte qualquer falha em [ApiException].
/// Devolve o JSON da resposta já decodificado (ou null quando a resposta é vazia).
Future<dynamic> _requisitar(
  String metodo,
  String caminho, {
  Map<String, dynamic>? corpo,
  Map<String, String>? consulta,
  bool autenticada = true,
}) async {
  var url = Uri.parse('$apiUrl/$caminho');
  if (consulta != null && consulta.isNotEmpty) {
    url = url.replace(queryParameters: consulta);
  }

  final cabecalhos = <String, String>{'Content-Type': 'application/json'};
  final token = _token;
  if (autenticada && token != null) {
    cabecalhos['Authorization'] = 'Bearer $token';
  }

  final corpoJson = corpo == null ? null : jsonEncode(corpo);

  final http.Response resposta;
  try {
    resposta = await _enviar(metodo, url, cabecalhos, corpoJson);
  } catch (_) {
    throw ApiException(
      'Não foi possível conectar ao servidor. Verifique se a API está em execução.',
    );
  }

  if (resposta.statusCode >= 200 && resposta.statusCode < 300) {
    if (resposta.body.isEmpty) return null;
    try {
      return jsonDecode(resposta.body);
    } on FormatException {
      throw ApiException(
        'Resposta inválida do servidor.',
        statusCode: resposta.statusCode,
      );
    }
  }

  if (resposta.statusCode == 401 && autenticada) {
    // Só a primeira resposta 401 dispara o aviso: várias chamadas podem falhar juntas.
    if (_token != null) {
      _token = null;
      aoSessaoExpirar?.call();
    }
    throw ApiException('Sessão expirada. Entre novamente.', statusCode: 401);
  }

  throw ApiException(_mensagemDeErro(resposta), statusCode: resposta.statusCode);
}

Future<http.Response> _enviar(
  String metodo,
  Uri url,
  Map<String, String> cabecalhos,
  String? corpo,
) {
  switch (metodo) {
    case 'GET':
      return _cliente.get(url, headers: cabecalhos);
    case 'POST':
      return _cliente.post(url, headers: cabecalhos, body: corpo);
    case 'PATCH':
      return _cliente.patch(url, headers: cabecalhos, body: corpo);
    default:
      throw ArgumentError('Método HTTP não suportado: $metodo');
  }
}

/// A API responde erros como {"message": "..."}; usamos esse texto quando existir.
String _mensagemDeErro(http.Response resposta) {
  try {
    final dados = jsonDecode(resposta.body);
    if (dados is Map<String, dynamic> && dados['message'] is String) {
      return dados['message'] as String;
    }
  } on FormatException catch (_) {
    // Corpo sem JSON: cai na mensagem genérica abaixo.
  }
  return 'Erro ${resposta.statusCode} ao falar com o servidor.';
}
