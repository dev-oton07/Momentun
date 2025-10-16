import 'dart:convert';

class Usuario {
  final int idUsuario;
  final String nome;
  final String email;
  final String senha;
  final String foto;
  final String publicId;

  Usuario({
    required this.idUsuario,
    required this.nome,
    required this.email,
    required this.senha,
    required this.foto,
    required this.publicId
  });

  // Construtor para criar um Usuario a partir de um Map JSON
  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['ID_Usuario'] as int,
      nome: json['Nome'] as String,
      email: json['Email'] as String,
      senha: json['Senha'] as String,
      // Trata a foto: se for nula ou vazia, assume string vazia.
      foto: json['foto'] as String? ?? '',
      publicId: json['public_id'] as String? ?? ''
    );
  }

  // Permite criar uma cópia do objeto, alterando apenas os campos fornecidos.
  Usuario copyWith({
    int? idUsuario,
    String? nome,
    String? email,
    String? foto,
  }) {
    return Usuario(
      idUsuario: idUsuario ?? this.idUsuario,
      nome: nome ?? this.nome,
      email: email ?? this.email,
      senha: senha ?? this.senha,
      foto: foto ?? this.foto,
      publicId: publicId ?? this.publicId
    );
  }
}
