import 'package:flutter/material.dart';
import './objects/obj_usuario.dart';
import './services/usuario_service.dart';
import 'package:http/http.dart' as http;
import 'dart:io' show File;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';

class AlterarPerfil extends StatefulWidget {
  final Usuario usuario; // Agora recebe o objeto completo

  const AlterarPerfil({required this.usuario, super.key});

  @override
  State<AlterarPerfil> createState() => _AlterarPerfilState();
}

class _AlterarPerfilState extends State<AlterarPerfil> {
  final UsuarioService _usuarioService = UsuarioService();
  late Usuario _usuarioAtual;

  @override
  void initState() {
    super.initState();
    _usuarioAtual = widget.usuario;
  }

  @override
  Widget build(BuildContext context) {
    final id = _usuarioAtual.idUsuario;
    final nome = _usuarioAtual.nome;
    final email = _usuarioAtual.email;
    final senha = _usuarioAtual.senha;
    final foto = _usuarioAtual.foto.isEmpty
        ? UsuarioService.DEFAULT_IMAGE_URL
        : _usuarioAtual.foto;
    final publicID = _usuarioAtual.publicId;

    return Column(
      children: [
        Container(
          width: 310,
          padding: const EdgeInsets.symmetric(horizontal: 85, vertical: 12),
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: double.infinity,
                child: Text(
                  'Editar perfil',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 14,
                    fontFamily: 'Poppins',
                    height: 1.2,
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    InkWell(
                      onTap: () async {
                        final ImagePicker picker = ImagePicker();
                        final pickedFile = await picker.pickImage(
                          source: ImageSource.gallery,
                        );

                        if (pickedFile != null) {
                          Uint8List bytes;
                          if (kIsWeb) {
                            bytes = await pickedFile.readAsBytes();
                          } else {
                            bytes = await File(pickedFile.path).readAsBytes();
                          }

                          try {
                            final cloudResult = await uploadFotoCloudinary(
                              id,
                              bytes,
                              publicID,
                            );
                            final url = cloudResult['url']!;
                            final newPublicId = cloudResult['publicId']!;

                            final usuarioAtualizado = Usuario(
                              idUsuario: id,
                              nome: nome,
                              email: email,
                              senha: senha,
                              foto: url,
                              publicId: newPublicId,
                            );

                            await _usuarioService.atualizarUsuario(
                              usuarioAtualizado,
                            );

                            setState(() {
                              _usuarioAtual = usuarioAtualizado;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Foto atualizada com sucesso!'),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erro ao atualizar foto: $e'),
                              ),
                            );
                          }
                        }
                      },
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(foto),
                        onBackgroundImageError: (exception, stackTrace) {
                          print('Erro ao carregar imagem: $exception');
                        },
                      ),
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () async {
                        final TextEditingController nomeController =
                            TextEditingController(text: nome);

                        final novoNome = await showDialog<String>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Alterar nome'),
                            content: TextField(
                              controller: nomeController,
                              decoration: const InputDecoration(
                                labelText: 'Novo nome',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(
                                  context,
                                  nomeController.text.trim(),
                                ),
                                child: const Text('Salvar'),
                              ),
                            ],
                          ),
                        );

                        if (novoNome != null &&
                            novoNome.isNotEmpty &&
                            novoNome != nome) {
                          try {
                            final usuarioAtualizado = Usuario(
                              idUsuario: id,
                              nome: novoNome,
                              email: email,
                              senha: senha,
                              foto: _usuarioAtual.foto,
                              publicId: _usuarioAtual.publicId,
                            );

                            await _usuarioService.atualizarUsuario(
                              usuarioAtualizado,
                            );

                            setState(() {
                              _usuarioAtual = usuarioAtualizado;
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Nome atualizado com sucesso!'),
                              ),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erro ao atualizar nome: $e'),
                              ),
                            );
                          }
                        }
                      },
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          nome,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.black,
                            fontSize: 32,
                            fontFamily: 'Poppins',
                            height: 1.2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<Map<String, dynamic>> uploadFotoCloudinary(
    int userId,
    Uint8List bytes,
    String? oldPublicID,
  ) async {
    final response = await http.put(
      Uri.parse('https://api-cloudinary.vercel.app/userPhoto/$userId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'image': base64Encode(bytes), 'publicID': oldPublicID}),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Erro ao enviar imagem para Cloudinary: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    return {'url': data['url'], 'publicId': data['publicID']};
  }
}
