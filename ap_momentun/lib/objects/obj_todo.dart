class ToDo {
  final int idTarefa;
  final int idUsuario;
  final int idTipo;
  final String titulo;
  final String descricao;
  final int prioridade;
  final DateTime dataCriacao;
  final DateTime dataValidade;



  ToDo({
    required this.idTarefa,
    required this.idUsuario,
    required this.idTipo,
    required this.titulo,
    required this.descricao,
    required this.prioridade,
    required this.dataCriacao,
    required this.dataValidade,
  });

  factory ToDo.fromJson(Map<String, dynamic> json) {
    return ToDo(
      idTarefa: json['ID_Tarefa'],
      idUsuario: json['ID_Usuario'],
      idTipo: json['ID_Tipo'],
      titulo: json['Titulo'],
      descricao: json['Descricao'],
      prioridade: json['Dificulade'],
      dataCriacao: DateTime.parse(json['Data_Criacao']).toLocal(),
      dataValidade: DateTime.parse(json['Data_Validade']).toLocal(),
    );
  }
}
