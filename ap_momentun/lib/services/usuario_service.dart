import '../objects/obj_usuario.dart';
import 'api_service.dart';

class UsuarioService {
  // URL para a imagem padrão caso a URL do usuário esteja vazia ou falhe
  static const String DEFAULT_IMAGE_URL =
      "https://res.cloudinary.com/drtemkqnf/image/upload/v1759070356/logo_w6pfz0.png";

  // 1. Método para buscar o perfil do usuário
  Future<Usuario?> buscarUsuario(int id) async {
    try {
      final responseBody = await get('usuario/$id');

      if (responseBody.containsKey('recordset') &&
          responseBody['recordset'] is List &&
          responseBody['recordset'].isNotEmpty) {
        final Map<String, dynamic> usuarioJsonMap =
            responseBody['recordset'][0];
        final Usuario usuario = Usuario.fromJson(usuarioJsonMap);

        if (usuario.foto.isEmpty) {
          return usuario.copyWith(foto: DEFAULT_IMAGE_URL);
        }
        return usuario;
      }

      print('Erro: O array "recordset" está vazio ou mal formatado.');
      return null;
    } catch (e) {
      print('Ocorreu um erro na busca do usuário: $e');
      return null;
    }
  }

  Future<Usuario?> atualizarUsuario(Usuario usuario) async {
    try {
      final responseBody = await patch(
        'usuario',
        body: {
          "id": usuario.idUsuario,
          "nome": usuario.nome,
          "email": usuario.email,
          "senha": usuario.senha,
          "foto": usuario.foto,
          "public_id": usuario.publicId,
        },
      );

      if (responseBody.containsKey('recordset') &&
          responseBody['recordset'] is List &&
          responseBody['recordset'].isNotEmpty) {
        final Map<String, dynamic> usuarioJsonMap =
            responseBody['recordset'][0];
        return Usuario.fromJson(usuarioJsonMap);
      }

      print("Usuário atualizado com sucesso: $responseBody");
      return usuario;
    } catch (e) {
      print('Ocorreu um erro ao atualizar o usuário: $e');
      return null;
    }
  }

  Future<bool> loginUsuario(String email, String senha) async {
    try {
      final data = {'email': email, 'senha': senha};
      final response = await post("usuario/login", data);

      if (response['message'] == 'LOGIN BEM-SUCEDIDO') {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Erro no login: $e');
      return false;
    }
  }
}
