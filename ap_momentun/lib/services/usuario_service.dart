import '../objects/obj_usuario.dart';
import 'api_service.dart';

class UsuarioService {
  // URL para a imagem padrão caso a URL do usuário esteja vazia ou falhe
  static const String DEFAULT_IMAGE_URL =
      "https://res.cloudinary.com/drtemkqnf/image/upload/v1759070356/logo_w6pfz0.png";

  /// Faz o login e guarda o token da sessão. A API devolve o token e o usuário numa única resposta.
  /// Lança [ApiException] se o e-mail ou a senha estiverem errados ou se a API estiver fora do ar.
  Future<Usuario> loginUsuario(String email, String senha) async {
    final dados = await post(
      'usuario/login',
      {'email': email, 'senha': senha},
      autenticada: false,
    ) as Map<String, dynamic>;

    definirToken(dados['token'] as String);

    final usuario = Usuario.fromJson(dados['usuario'] as Map<String, dynamic>);
    if (usuario.foto.isEmpty) {
      return usuario.copyWith(foto: DEFAULT_IMAGE_URL);
    }
    return usuario;
  }

  /// Atualiza nome, e-mail e foto do usuário logado (a senha não é alterada por aqui).
  /// Devolve o usuário como ficou na API; lança [ApiException] se a atualização falhar.
  Future<Usuario> atualizarUsuario(Usuario usuario) async {
    final dados = await patch(
      'usuario',
      body: {
        'nome': usuario.nome,
        'email': usuario.email,
        'foto': usuario.foto,
        'publicId': usuario.publicId,
      },
    ) as Map<String, dynamic>;

    return Usuario.fromJson(dados);
  }
}
