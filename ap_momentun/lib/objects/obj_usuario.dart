class Usuario {
  final int idUsuario;
  final String nome;
  final String email;
  final String foto;
  final String publicId;

  Usuario({
    required this.idUsuario,
    required this.nome,
    required this.email,
    required this.foto,
    required this.publicId,
  });

  // Cria um Usuario a partir do JSON da API (a API nunca envia a senha).
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['id'] as int,
      nome: json['nome'] as String,
      email: json['email'] as String,
      // Trata a foto: se for nula ou vazia, assume string vazia.
      foto: json['foto'] as String? ?? '',
      publicId: json['publicId'] as String? ?? '',
    );
  }

  // Permite criar uma cópia do objeto, alterando apenas os campos fornecidos.
  Usuario copyWith({
    int? idUsuario,
    String? nome,
    String? email,
    String? foto,
    String? publicId,
  }) {
    return Usuario(
      idUsuario: idUsuario ?? this.idUsuario,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      foto: foto ?? this.foto,
      publicId: publicId ?? this.publicId,
    );
  }
}
