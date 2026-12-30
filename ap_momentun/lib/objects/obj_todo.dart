class ToDo {
  final int idTarefa;
  final int idUsuario;
  final int idTipo;
  final String titulo;
  final String descricao;
  final int dificuldade;
  final DateTime dataCriacao;
  final DateTime dataValidade;

  ToDo({
    required this.idTarefa,
    required this.idUsuario,
    required this.idTipo,
    required this.titulo,
    required this.descricao,
    required this.dificuldade,
    required this.dataCriacao,
    required this.dataValidade,
  });

  // A API envia as datas em UTC (ISO 8601); aqui convertemos para o horário local do aparelho.
  factory ToDo.fromJson(Map<String, dynamic> json) {
    return ToDo(
      idTarefa: json['id'] as int,
      idUsuario: json['idUsuario'] as int,
      idTipo: json['idTipo'] as int,
      titulo: json['titulo'] as String,
      descricao: json['descricao'] as String? ?? '',
      dificuldade: json['dificuldade'] as int,
      dataCriacao: DateTime.parse(json['dataCriacao'] as String).toLocal(),
      dataValidade: DateTime.parse(json['dataValidade'] as String).toLocal(),
    );
  }
}
