
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

class CalendarioHorizontal extends StatefulWidget {
  final ValueChanged<DateTime>? onDateSelected;

  const CalendarioHorizontal({super.key, this.onDateSelected});

  @override
  State<CalendarioHorizontal> createState() => _CalendarioHorizontalState();
}

class _CalendarioHorizontalState extends State<CalendarioHorizontal> {
  late ScrollController _scrollController;
  late List<DateTime> _diasDoMes;
  late int _diaAtualIndex;
  int? diaSelecionadoIndex;

  final double _itemWidth = 65.0;
  // Margem lateral de cada item (veja o Container em _buildItemDia).
  final double _itemMargin = 4.0;

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('pt_BR', null);

    _scrollController = ScrollController();
    _gerarDiasDoMes();

    diaSelecionadoIndex = _diaAtualIndex;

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
    if (!mounted || !_scrollController.hasClients) return;

    // Pega a largura total da tela
    final screenWidth = MediaQuery.of(context).size.width;

    // Cada item ocupa a largura do card MAIS as margens dos dois lados.
    final larguraDoItem = _itemWidth + 2 * _itemMargin;

    // Calcula o deslocamento necessário para centralizar o item
    // Posição do item - (metade da tela) + (metade do item)
    final offset =
        (_diaAtualIndex * larguraDoItem) - (screenWidth / 2) + (larguraDoItem / 2);

    // Nos primeiros dias do mês o cálculo dá negativo; limita ao início da lista.
    final maximo = _scrollController.position.maxScrollExtent;
    _scrollController.jumpTo(offset.clamp(0.0, maximo).toDouble());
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
          final estaSelecionado = index == diaSelecionadoIndex;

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
          diaSelecionadoIndex = index;
        });
         widget.onDateSelected?.call(dia);
      },
      child: Container(
        width: _itemWidth,
        margin: EdgeInsets.symmetric(horizontal: _itemMargin, vertical: 8),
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