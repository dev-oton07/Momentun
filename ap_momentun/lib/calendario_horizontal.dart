// lib/calendario_horizontal.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class CalendarioHorizontal extends StatefulWidget {
  const CalendarioHorizontal({super.key});

  @override
  State<CalendarioHorizontal> createState() => _CalendarioHorizontalState();
}

class _CalendarioHorizontalState extends State<CalendarioHorizontal> {
  late ScrollController _scrollController;
  late List<DateTime> _diasDoMes;
  late int _diaAtualIndex;
  int? _diaSelecionadoIndex;

  // Define uma largura fixa para cada item da lista
  final double _itemWidth = 65.0;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('pt_BR', null); // Inicializa para português

    _scrollController = ScrollController();
    _gerarDiasDoMes();

    _diaSelecionadoIndex = _diaAtualIndex; // Inicia com o dia atual selecionado

    // Rola para o dia atual APÓS a interface ser construída
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _centralizarDiaAtual();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Gera a lista de todos os dias do mês corrente.
  void _gerarDiasDoMes() {
    final hoje = DateTime.now();
    final primeiroDiaDoMes = DateTime(hoje.year, hoje.month, 1);
    // Truque para pegar o último dia: pegue o dia 0 do próximo mês
    final ultimoDiaDoMes = DateTime(hoje.year, hoje.month + 1, 0);
    final totalDias = ultimoDiaDoMes.day;

    _diasDoMes = List.generate(totalDias, (index) {
      return primeiroDiaDoMes.add(Duration(days: index));
    });

    // O índice do dia atual na lista (ex: dia 15 é o índice 14)
    _diaAtualIndex = hoje.day - 1;
  }

  /// Calcula a posição e rola a lista para centralizar o dia atual.
  void _centralizarDiaAtual() {
    // Pega a largura total da tela
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Calcula o deslocamento necessário para centralizar o item
    // Posição do item - (metade da tela) + (metade do item)
    final offset = (_diaAtualIndex * _itemWidth) - (screenWidth / 2) + (_itemWidth / 2);

    _scrollController.jumpTo(offset);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90, // Altura fixa para o componente
      child: ListView.builder(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        itemCount: _diasDoMes.length,
        itemBuilder: (context, index) {
          final dia = _diasDoMes[index];
          final ehHoje = index == _diaAtualIndex;
          final estaSelecionado = index == _diaSelecionadoIndex;

          return _buildItemDia(dia, ehHoje, estaSelecionado, index);
        },
      ),
    );
  }

  Widget _buildItemDia(DateTime dia, bool ehHoje, bool estaSelecionado, int index) {
    // Formata o dia da semana para 3 letras (ex: 'SEG', 'TER')
    final nomeDiaSemana = DateFormat('E', 'pt_BR').format(dia).toUpperCase();

    return GestureDetector(
      onTap: () {
        setState(() {
          _diaSelecionadoIndex = index;
        });
        // Aqui você pode adicionar uma lógica para quando um dia for clicado
        print('Dia selecionado: ${DateFormat('dd/MM/yyyy').format(dia)}');
      },
      child: Container(
        width: _itemWidth,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: estaSelecionado ? const Color.fromRGBO(69, 65, 119, 1.0) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: ehHoje && !estaSelecionado
              ? Border.all(color: const Color.fromRGBO(123, 115, 235, 1.0), width: 2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              nomeDiaSemana,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: estaSelecionado ? Colors.white : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              dia.day.toString(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: estaSelecionado ? Colors.white : Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}