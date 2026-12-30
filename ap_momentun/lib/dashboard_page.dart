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
  // Guarda o usuário atual: o perfil pode mudar (nome, foto) enquanto o painel está aberto.
  late Usuario _usuario;
  late Future<List<ToDo>> futureToDoTasks;
  late Future<List<ToDo>> doneToDoTasks;
  DateTime _dataSelecionada = DateTime.now();

  @override
  void initState() {
    super.initState();
    _usuario = widget.usuario;
    futureToDoTasks = _buscarPendentes();
    doneToDoTasks = _buscarConcluidas();
  }

  // As pendentes são pedidas à API só do dia selecionado no calendário.
  Future<List<ToDo>> _buscarPendentes() {
    return fetchToDoTasks(_usuario.idUsuario, dia: _dataSelecionada);
  }

  Future<List<ToDo>> _buscarConcluidas() {
    return fetchDoneTasks(_usuario.idUsuario);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    a = DateTime(a.year, a.month, a.day);
    b = DateTime(b.year, b.month, b.day);
    return a == b;
  }

  Future<void> _criarToDo(String titulo, String descricao) async {
    // A tarefa vence no fim do dia que está selecionado no calendário.
    final validade = DateTime(
      _dataSelecionada.year,
      _dataSelecionada.month,
      _dataSelecionada.day,
      23,
      59,
    );

    try {
      await criarTarefa(
        titulo: titulo,
        descricao: descricao,
        dataValidade: validade,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tarefa criada com sucesso!')),
      );
      setState(() {
        futureToDoTasks = _buscarPendentes();
      });
    } on ApiException catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro.message)),
      );
    }
  }

  Future<void> _concluirTarefa(ToDo tarefa) async {
    try {
      await marcarTarefaComoConcluida(tarefa.idTarefa);

      if (!mounted) return;
      setState(() {
        futureToDoTasks = _buscarPendentes();
        doneToDoTasks = _buscarConcluidas();
      });
    } on ApiException catch (erro) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(erro.message)),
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

          if (result == null || !mounted) return;

          final titulo = (result['title'] as String).trim();
          if (titulo.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Informe um título para a tarefa.')),
            );
            return;
          }
          await _criarToDo(titulo, result['description'] ?? '');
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
                child: _buildHeader(_usuario),
              ),
              const SizedBox(height: 24),

              CalendarioHorizontal(
                onDateSelected: (DateTime data) {
                  setState(() {
                    _dataSelecionada = DateTime(data.year, data.month, data.day);
                    futureToDoTasks = _buscarPendentes();
                  });
                },
              ),

              const SizedBox(height: 24),

              _buildTaskSection('Tarefas Pendentes', futureToDoTasks, Colors.blue,
                  Icons.radio_button_unchecked,
                  concluidas: false),

              _buildTaskSection('Tarefas Concluídas', doneToDoTasks, Colors.green,
                  Icons.check_circle,
                  concluidas: true),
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
                  child: AlterarPerfil(
                    usuario: usuario,
                    // Atualiza o avatar do painel e o que o diálogo mostrar da próxima vez.
                    aoAtualizar: (usuarioAtualizado) {
                      setState(() {
                        _usuario = usuarioAtualizado;
                      });
                    },
                  ),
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
      String title, Future<List<ToDo>> futureTasks, Color taskColor, IconData taskIcon,
      {required bool concluidas}) {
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

                  // As pendentes já vêm filtradas pela API; as concluídas ainda são filtradas aqui.
                  final todosFiltrados = todos.where((tarefa) {
                    return _isSameDay(tarefa.dataValidade.toLocal(), _dataSelecionada);
                  }).toList();

                  if (todosFiltrados.isEmpty) {
                    return const Text('Nenhuma tarefa encontrada neste dia.');
                  }

                  return ListView(
                    children: todosFiltrados
                        .map((task) =>
                            _buildTaskCard(task, taskColor, taskIcon, concluidas))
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

  Widget _buildTaskCard(ToDo task, Color color, IconData icon, bool concluida) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          // Tarefa concluída só mostra o ícone; o botão de concluir existe apenas nas pendentes.
          child: concluida
              ? Icon(icon, color: color)
              : IconButton(
                  icon: const Icon(Icons.check, color: Colors.blue),
                  onPressed: () => _concluirTarefa(task),
                ),
        ),
        title: Text(task.titulo),
        subtitle: Text('Dificuldade: ${task.dificuldade}'),
      ),
    );
  }
}
