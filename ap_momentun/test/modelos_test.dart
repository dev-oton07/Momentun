import 'package:flutter_test/flutter_test.dart';
import 'package:ap_momentun/objects/obj_todo.dart';
import 'package:ap_momentun/objects/obj_usuario.dart';

void main() {
  group('Usuario.fromJson', () {
    test('lê os campos em camelCase enviados pela API', () {
      final usuario = Usuario.fromJson({
        'id': 7,
        'nome': 'Davi',
        'email': 'davi@exemplo.com',
        'foto': 'https://exemplo.com/foto.png',
        'publicId': 'abc123',
      });

      expect(usuario.idUsuario, 7);
      expect(usuario.nome, 'Davi');
      expect(usuario.email, 'davi@exemplo.com');
      expect(usuario.foto, 'https://exemplo.com/foto.png');
      expect(usuario.publicId, 'abc123');
    });

    test('foto e publicId nulos viram texto vazio', () {
      final usuario = Usuario.fromJson({
        'id': 1,
        'nome': 'Ana',
        'email': 'ana@exemplo.com',
        'foto': null,
        'publicId': null,
      });

      expect(usuario.foto, '');
      expect(usuario.publicId, '');
    });

    test('copyWith altera só o que for informado', () {
      final original = Usuario(
        idUsuario: 1,
        nome: 'Ana',
        email: 'ana@exemplo.com',
        foto: 'a.png',
        publicId: 'p1',
      );

      final copia = original.copyWith(foto: 'b.png', publicId: 'p2');

      expect(copia.foto, 'b.png');
      expect(copia.publicId, 'p2');
      expect(copia.nome, 'Ana');
      expect(copia.idUsuario, 1);
    });
  });

  group('ToDo.fromJson', () {
    final json = {
      'id': 12,
      'idUsuario': 7,
      'idTipo': 1,
      'titulo': 'Estudar Node',
      'descricao': 'Capítulo 3',
      'dificuldade': 2,
      'dataCriacao': '2026-11-20T12:00:00.000Z',
      'dataValidade': '2026-11-24T15:00:00.000Z',
    };

    test('lê os campos enviados pela API', () {
      final tarefa = ToDo.fromJson(json);

      expect(tarefa.idTarefa, 12);
      expect(tarefa.idUsuario, 7);
      expect(tarefa.idTipo, 1);
      expect(tarefa.titulo, 'Estudar Node');
      expect(tarefa.descricao, 'Capítulo 3');
      expect(tarefa.dificuldade, 2);
    });

    test('converte as datas de UTC para o horário local sem mudar o instante', () {
      final tarefa = ToDo.fromJson(json);

      expect(tarefa.dataValidade.isUtc, isFalse);
      expect(tarefa.dataValidade.toUtc(), DateTime.utc(2026, 11, 24, 15));
      expect(tarefa.dataCriacao.toUtc(), DateTime.utc(2026, 11, 20, 12));
    });

    test('descrição nula vira texto vazio', () {
      final tarefa = ToDo.fromJson({...json, 'descricao': null});

      expect(tarefa.descricao, '');
    });
  });
}
