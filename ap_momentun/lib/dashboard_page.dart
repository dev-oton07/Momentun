import 'package:flutter/material.dart';
import 'services/api_service.dart';
import 'calendario_horizontal.dart'; 

class DashboardPage extends StatefulWidget {
  final Usuario usuario; // A tela recebe o usuário logado

  const DashboardPage({super.key, required this.usuario});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<List<ToDoTask>> futureToDoTasks;

  @override
  void initState() {
    super.initState();
    futureToDoTasks = fetchToDoTasks();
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
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTaskSection(
                          'To Do',
                          futureToDoTasks,
                          Colors.blue,
                          Icons.circle_outlined,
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
    );
  }

  Widget _buildHeader(Usuario usuario) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Momentum',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold), // Tamanho ajustado
        ),
        const CircleAvatar(
          backgroundColor: Colors.black,
          child: Icon(Icons.person, color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildTaskSection(
    String title,
    Future<List<ToDoTask>> futureTasks,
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
        FutureBuilder<List<ToDoTask>>(
          future: futureTasks,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator()); // Centralizado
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

  Widget _buildTaskCard(ToDoTask task, Color color, IconData icon) {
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
        subtitle: Text('Dificuldade: ${task.dificuldade ?? 'Não informada'}'),
      ),
    );
  }
}