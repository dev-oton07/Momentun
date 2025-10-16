import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'calendario_horizontal.dart';
import './objects/obj_todo.dart';
import './objects/obj_usuario.dart';
import 'alterar_perfil.dart';
import './services/usuario_service.dart';

class DashboardPage extends StatefulWidget {
  final Usuario usuario; // A tela recebe o usuário logado

  const DashboardPage({super.key, required this.usuario});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<ToDo>> futureToDoTasks;
  late Future<List<ToDo>> doneToDoTasks;

  @override
  void initState() {
    super.initState();
    futureToDoTasks = fetchToDoTasks();
    doneToDoTasks = fetchDoneTasks();
  }

  Future<List<ToDo>> fetchToDoTasks() async {
    final endpoint = 'todo/${widget.usuario.idUsuario}';
    final response = await get(endpoint);

    final List<dynamic> data = response['recordset'] ?? [];

    return data.map((json) => ToDo.fromJson(json)).toList();
  }

  Future<List<ToDo>> fetchDoneTasks() async {
    final endpoint = 'done/${widget.usuario.idUsuario}';
    final response = await get(endpoint);

    final List<dynamic> data = response['recordset'] ?? [];

    return data.map((json) => ToDo.fromJson(json)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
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
              const CalendarioHorizontal(),
              const SizedBox(height: 24),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
                        child: Text(
                          'Tarefas Pendentes',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTaskSection(
                                  '',
                                  futureToDoTasks,
                                  Colors.blue,
                                  Icons.check_circle,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              /* Expanded(
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16.0),
    // 1. Column para separar o título fixo da lista rolável.
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ================== TÍTULO FIXO ==================
        const Padding(
          padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
          child: Text(
            'Tarefas Concluidas',
            style: TextStyle(
              color: Colors.blue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // ================== LISTA ROLÁVEL ==================
        // 2. Expanded faz a lista ocupar todo o espaço restante.
        Expanded(
          // 3. ListView.builder é a forma mais eficiente de criar listas.
          child: ListView.builder(
            itemCount: doneToDoTasks.length,
            itemBuilder: (context, index) {
              // Pega a tarefa específica para esta linha.
              final task = doneToDoTasks[index];

              // 4. ListTile é perfeito para criar cada item da lista.
              return ListTile(
                // Supondo que seu objeto 'task' tenha uma propriedade 'title'.
                title: Text(task.title),

                // 5. 'trailing' é o lugar ideal para o botão de ação.
                trailing: IconButton(
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.green, // Cor do ícone
                  ),
                  onPressed: () {
                    // Ação a ser executada ao clicar no botão.
                    // Você tem acesso à 'task' específica desta linha.
                    print('Botão da tarefa "${task.title}" foi clicado!');
                    // Ex: marcarTarefaComoPendente(task.id);
                  },
                ),
              );
            },
          ),
        ),
      ],
    ),
  ),
),
*/
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 16.0, bottom: 8.0),
                        child: Text(
                          'Tarefas Concluidas',
                          style: TextStyle(
                            color: Colors.blue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildTaskSection(
                                  '',
                                  doneToDoTasks, // Supondo que esta variável exista
                                  Colors.blue,
                                  Icons.check_circle,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Usuario usuario) {
    final fotoUrl = usuario.foto.isEmpty
        ? UsuarioService.DEFAULT_IMAGE_URL
        : usuario.foto;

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
    String title,
    Future<List<ToDo>> futureTasks,
    Color taskColor,
    IconData taskIcon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        FutureBuilder<List<ToDo>>(
          future: futureTasks,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              ); // Centralizado
            } else if (snapshot.hasError) {
              return Text('Erro: ${snapshot.error}');
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              return Column(
                children: snapshot.data!.map((task) {
                  return _buildTaskCard(task, taskColor, taskIcon);
                }).toList(),
              );
            } else {
              return const Text('Nenhuma tarefa encontrada.');
            }
          },
        ),
      ],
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
          child: Icon(icon, color: color),
        ),
        title: Text(task.titulo),
        subtitle: Text('Dificuldade: ${task.prioridade ?? 'Não informada'}'),
      ),
    );
  }
}
