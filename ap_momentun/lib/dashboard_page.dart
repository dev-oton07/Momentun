// lib/dashboard_page.dart

import 'package:flutter/material.dart';
import 'services/api_service.dart'; // Importa o serviço de API
import 'calendario_horizontal.dart'; // Importação do calendário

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
    // Inicia a requisição para buscar as tarefas
    futureToDoTasks = fetchToDoTasks();
  }

  // O MÉTODO BUILD CORRIGIDO E UNIFICADO
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F0F0),
      // 1. DRAWER ADICIONADO AQUI, NO SCAFFOLD PRINCIPAL
      // Substitua todo o seu widget Drawer por este
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // NOVO CABEÇALHO QUE MOSTRA DADOS DO USUÁRIO
            UserAccountsDrawerHeader(
              accountName: Text(
                widget.usuario.nome, // Pega o nome do usuário logado
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              accountEmail: Text(
                // Se você tiver o email do usuário, pode colocar aqui.
                // Ex: widget.usuario.email
                "email.do.usuario@exemplo.com",
                style: const TextStyle(fontWeight: FontWeight.w300),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 50, color: Colors.blue),
              ),
              decoration: const BoxDecoration(color: Colors.blue),
            ),

            // OPÇÃO DE PERFIL
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Meu Perfil'),
              onTap: () {
                Navigator.pop(context); // Fecha o drawer
                // Adicione sua navegação para a página de perfil aqui
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Navegando para a página de Perfil...'),
                  ),
                );
              },
            ),

            const Divider(), // Adiciona uma linha de separação
            // OPÇÃO DE SAIR (LOGOUT)
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Sair'),
              onTap: () {
                Navigator.pop(context); // Fecha o drawer
                // Adicione sua lógica de logout aqui.
                // Geralmente, isso envolve limpar dados salvos e voltar para a tela de login.
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saindo do aplicativo...')),
                );
              },
            ),
          ],
        ),
      ),
      // O corpo da sua página continua aqui
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Padding horizontal apenas para o header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16.0,
                16.0,
                16.0,
                0,
              ), // Ajuste no padding
              child: _buildHeader(context),
            ),
            const SizedBox(height: 24),

            // Calendário Horizontal
            const CalendarioHorizontal(),

            const SizedBox(height: 24),

            // O Expanded garante que a lista de tarefas ocupe o espaço restante
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Usa o FutureBuilder para carregar as tarefas ToDo
                      _buildTaskSection(
                        'To Do',
                        futureToDoTasks,
                        Colors.blue,
                        Icons.circle_outlined,
                      ),
                      // Você pode adicionar outras seções de tarefas aqui
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 2. FUNÇÃO _buildHeader (SEM ALTERAÇÕES, JÁ ESTAVA CORRETA)
  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Momentum',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {
            // Este comando procura o Scaffold "pai" e abre o Drawer dele
            Scaffold.of(context).openDrawer();
          },
          tooltip: 'Abrir menu de navegação',
        ),
      ],
    );
  }

  // 3. FUNÇÕES _buildTaskSection E _buildTaskCard (SEM ALTERAÇÕES)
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
              return const Center(child: CircularProgressIndicator());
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
