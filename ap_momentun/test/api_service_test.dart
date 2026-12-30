import 'dart:convert';

import 'package:ap_momentun/services/api_service.dart';
import 'package:ap_momentun/services/usuario_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

// O charset evita problemas de codificação com acentos na resposta simulada.
http.Response _json(Object corpo, [int status = 200]) {
  return http.Response(
    jsonEncode(corpo),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

const _usuarioJson = {
  'id': 7,
  'nome': 'Davi',
  'email': 'davi@exemplo.com',
  'foto': '',
  'publicId': '',
};

const _tarefaJson = {
  'id': 12,
  'idUsuario': 7,
  'idTipo': 1,
  'titulo': 'Estudar Node',
  'descricao': 'Capítulo 3',
  'dificuldade': 2,
  'dataCriacao': '2026-11-20T12:00:00.000Z',
  'dataValidade': '2026-11-24T15:00:00.000Z',
};

// Aguarda a chamada e ignora o erro esperado de API (o teste olha o efeito colateral).
Future<void> _ignorandoErroDeApi(Future<Object?> chamada) async {
  try {
    await chamada;
  } on ApiException {
    // esperado nestes testes
  }
}

void main() {
  late List<http.Request> requisicoes;

  // Substitui o servidor por uma função que responde a cada requisição e registra o que foi enviado.
  void simular(http.Response Function(http.Request) responder) {
    definirClienteHttp(MockClient((request) async {
      requisicoes.add(request);
      return responder(request);
    }));
  }

  setUp(() {
    requisicoes = [];
    definirToken(null);
    aoSessaoExpirar = null;
  });

  group('login e sessão', () {
    test('o token do login é enviado nas chamadas seguintes', () async {
      simular((request) {
        if (request.url.path == '/usuario/login') {
          return _json({'token': 'abc.def.ghi', 'usuario': _usuarioJson});
        }
        return _json([_tarefaJson]);
      });

      final usuario = await UsuarioService().loginUsuario('davi@exemplo.com', 'segredo123');
      final concluidas = await fetchDoneTasks(usuario.idUsuario);

      expect(requisicoes[0].headers['Authorization'], isNull);
      expect(requisicoes[1].headers['Authorization'], 'Bearer abc.def.ghi');
      expect(requisicoes[1].url.path, '/done/7');
      expect(concluidas.length, 1);
      expect(concluidas.first.titulo, 'Estudar Node');
    });

    test('foto vazia recebe a imagem padrão', () async {
      simular((request) => _json({'token': 't', 'usuario': _usuarioJson}));

      final usuario = await UsuarioService().loginUsuario('davi@exemplo.com', 'segredo123');

      expect(usuario.foto, UsuarioService.DEFAULT_IMAGE_URL);
    });

    test('senha errada mostra a mensagem da API e não derruba a sessão', () async {
      var avisos = 0;
      aoSessaoExpirar = () => avisos++;
      simular((request) => _json({'message': 'E-mail ou senha inválidos'}, 401));

      try {
        await UsuarioService().loginUsuario('davi@exemplo.com', 'errada');
        fail('deveria lançar ApiException');
      } on ApiException catch (erro) {
        expect(erro.message, 'E-mail ou senha inválidos');
        expect(erro.statusCode, 401);
      }
      expect(avisos, 0);
    });

    test('401 em rota protegida limpa o token e avisa uma única vez', () async {
      var avisos = 0;
      aoSessaoExpirar = () => avisos++;
      definirToken('expirado');
      simular((request) => _json({'message': 'Token inválido ou expirado'}, 401));

      // Duas chamadas ao mesmo tempo, como acontece no painel (pendentes e concluídas).
      await Future.wait([
        _ignorandoErroDeApi(fetchDoneTasks(7)),
        _ignorandoErroDeApi(fetchToDoTasks(7, dia: DateTime(2026, 11, 24))),
      ]);

      expect(avisos, 1);

      await _ignorandoErroDeApi(fetchDoneTasks(7));
      expect(requisicoes.last.headers['Authorization'], isNull);
    });
  });

  group('tarefas', () {
    test('lista pendentes pedindo o dia local convertido para UTC', () async {
      simular((request) => _json([_tarefaJson]));

      final tarefas = await fetchToDoTasks(7, dia: DateTime(2026, 11, 24, 10, 30));

      final consulta = requisicoes.single.url.queryParameters;
      expect(requisicoes.single.url.path, '/todo/7');
      expect(consulta['de']!.endsWith('Z'), isTrue);
      expect(consulta['ate']!.endsWith('Z'), isTrue);
      // O intervalo enviado em UTC corresponde à meia-noite local do dia 24 até a do dia 25.
      expect(DateTime.parse(consulta['de']!).toLocal(), DateTime(2026, 11, 24));
      expect(DateTime.parse(consulta['ate']!).toLocal(), DateTime(2026, 11, 25));
      expect(tarefas.single.dificuldade, 2);
    });

    test('criar tarefa usa os nomes do contrato e manda a data em UTC', () async {
      simular((request) => _json({'message': 'Tarefa criada com sucesso'}, 201));

      await criarTarefa(
        titulo: 'Estudar',
        descricao: 'Capítulo 3',
        dataValidade: DateTime(2026, 11, 24, 23, 59),
      );

      final corpo = jsonDecode(requisicoes.single.body) as Map<String, dynamic>;
      expect(requisicoes.single.method, 'POST');
      expect(requisicoes.single.url.path, '/todo');
      expect(corpo['titulo'], 'Estudar');
      expect(corpo['idTipo'], 1);
      expect(corpo['dificuldade'], 1);
      expect((corpo['dataValidade'] as String).endsWith('Z'), isTrue);
      expect(corpo.containsKey('idUsuario'), isFalse);
    });

    test('concluir tarefa chama POST /todo/:id', () async {
      simular((request) => _json({'message': 'Tarefa concluída com sucesso'}));

      await marcarTarefaComoConcluida(12);

      expect(requisicoes.single.method, 'POST');
      expect(requisicoes.single.url.path, '/todo/12');
    });
  });

  group('erros', () {
    test('mensagem de erro da API vira ApiException', () async {
      simular((request) => _json({'message': 'E-mail já cadastrado'}, 409));

      try {
        await cadastrarUsuario('Ana', 'ana@exemplo.com', 'segredo123');
        fail('deveria lançar ApiException');
      } on ApiException catch (erro) {
        expect(erro.message, 'E-mail já cadastrado');
        expect(erro.statusCode, 409);
      }
    });

    test('cadastro não envia token', () async {
      definirToken('qualquer');
      simular((request) => _json({'message': 'Usuário cadastrado com sucesso'}, 201));

      await cadastrarUsuario('Ana', 'ana@exemplo.com', 'segredo123');

      expect(requisicoes.single.headers['Authorization'], isNull);
      expect(requisicoes.single.url.path, '/usuario/registro');
    });

    test('servidor fora do ar vira ApiException com texto amigável', () async {
      definirClienteHttp(MockClient((request) async {
        throw Exception('sem rede');
      }));

      try {
        await fetchDoneTasks(7);
        fail('deveria lançar ApiException');
      } on ApiException catch (erro) {
        expect(erro.message.contains('conectar'), isTrue);
        expect(erro.statusCode, isNull);
      }
    });

    test('erro sem JSON usa uma mensagem genérica com o status', () async {
      simular((request) => http.Response('<html>falha</html>', 502));

      try {
        await fetchDoneTasks(7);
        fail('deveria lançar ApiException');
      } on ApiException catch (erro) {
        expect(erro.message.contains('502'), isTrue);
      }
    });
  });

  group('intervaloDoDia', () {
    test('vai da meia-noite do dia até a meia-noite seguinte', () {
      final intervalo = intervaloDoDia(DateTime(2026, 11, 24, 18, 45));

      expect(intervalo.inicio, DateTime(2026, 11, 24));
      expect(intervalo.fim, DateTime(2026, 11, 25));
    });

    test('vira o mês e o ano corretamente', () {
      expect(intervaloDoDia(DateTime(2026, 11, 30)).fim, DateTime(2026, 12, 1));
      expect(intervaloDoDia(DateTime(2026, 12, 31)).fim, DateTime(2027, 1, 1));
    });
  });
}
