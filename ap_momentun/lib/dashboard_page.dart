import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'calendario_horizontal.dart';
import './objects/obj_todo.dart';
import './objects/obj_usuario.dart';
import 'alterar_perfil.dart';
import './services/usuario_service.dart';
import 'create_reminder_dialog.dart';

class DashboardPage extends StatefulWidget {
  final Usuario usuario;

  const DashboardPage({super.key, required this.usuario});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<ToDo>> futureToDoTasks;
  late Future<List<ToDo>> doneToDoTasks;
  DateTime _dataSelecionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    futureToDoTasks = fetchToDoTasks(widget.usuario.idUsuario);
    doneToDoTasks = fetchDoneTasks(widget.usuario.idUsuario);
  }

  // ✅ Função correta para comparar datas ignorando hora
  bool _isSameDay(DateTime a, DateTime b) {
    a = DateTime(a.year, a.month, a.day);
    b = DateTime(b.year, b.month, b.day);
    return a == b;
  }

  Future<void> _criarToDo(String titulo, String descricao) async {
    final body = {
      'id_usuario': widget.usuario.idUsuario,
      'id_tipo': 1,
      'titulo': titulo,
      'descricao': descricao,
      'prioridade': 1,
      'data_criacao': DateTime.now().toIso8601String(),
      'data_validade': DateTime.now().add(const Duration(days: 7)).toIso8601String(),
    };

    bool sucesso = await criarTarefa(body);

    if (sucesso && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarefa criada com sucesso!')),
      );
      setState(() {
        futureToDoTasks = fetchToDoTasks(widget.usuario.idUsuario);
      });
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erro ao criar tarefa')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await showDialog(
            context: context,
            builder: (context) => const CreateReminderDialog(),
          );

          if (result != null && result['title'] != null) {
            await _criarToDo(result['title'], result['description'] ?? '');
          }
        },
        backgroundColor: Colors.deepPurple,
        child: const Icon(Icons.add, color: Colors.white),
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: _buildHeader(widget.usuario),
              ),
              const SizedBox(height: 24),

              // ✅ Calendário que muda o dia selecionado
              CalendarioHorizontal(
                onDateSelected: (DateTime data) {
                  setState(() {
                    _dataSelecionada = DateTime(data.year, data.month, data.day);
                  });
                },
              ),

              const SizedBox(height: 24),
              _buildTaskSection('Tarefas Pendentes', futureToDoTasks, Colors.blue,
                  Icons.radio_button_unchecked),
              _buildTaskSection('Tarefas Concluídas', doneToDoTasks, Colors.green,
                  Icons.check_circle),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Usuario usuario) {
    final fotoUrl =
        usuario.foto.isEmpty ? UsuarioService.DEFAULT_IMAGE_URL : usuario.foto;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Momentum',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        InkWell(
          onTap: () {
            showDialog(
              context: context,
              barrierDismissible: true,
              builder: (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(20),
                child: Container(
                  width: 310,
                  constraints: const BoxConstraints(maxHeight: 300),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 12,
                        color: Colors.black.withOpacity(0.3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(16),
                  child: AlterarPerfil(usuario: usuario),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(50),
          child: CircleAvatar(
            radius: 22,
            backgroundImage: NetworkImage(fotoUrl),
            onBackgroundImageError: (_, __) =>
                const Icon(Icons.person, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildTaskSection(
      String title, Future<List<ToDo>> futureTasks, Color taskColor, IconData taskIcon) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.blue, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            Expanded(
              child: FutureBuilder<List<ToDo>>(
                future: futureTasks,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Text('Erro: ${snapshot.error}');
                  }

                  final todos = snapshot.data ?? [];

                  print("===== LISTA DE TAREFAS =====");
                  for (var t in todos) {
                    print("Título: ${t.titulo} | Validade: ${t.dataValidade.toLocal()}");
                  }
                  print("Dia selecionado: $_dataSelecionada");
                  print("============================");

                  final todosFiltrados = todos.where((tarefa) {
                    return _isSameDay(tarefa.dataValidade.toLocal(), _dataSelecionada);
                  }).toList();

                  if (todosFiltrados.isEmpty) {
                    return const Text('Nenhuma tarefa encontrada neste dia.');
                  }

                  return ListView(
                    children: todosFiltrados
                        .map((task) => _buildTaskCard(task, taskColor, taskIcon))
                        .toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(ToDo task, Color color, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: IconButton(
            icon: const Icon(Icons.check, color: Colors.blue),
            onPressed: () async {
            try {
              await marcarTarefaComoConcluida(task.idTarefa);
              setState(() {
                futureToDoTasks = fetchToDoTasks();
                doneToDoTasks = fetchDoneTasks();
              });
            } catch (e) {
              print(e);
            }
          },
          ),
        ),
        title: Text(task.titulo),
        subtitle: Text('Dificuldade: ${task.prioridade ?? 'Não informada'}'),
      ),
    );
  }
}


