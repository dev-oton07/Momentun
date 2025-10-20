import 'package:flutter/material.dart';

class CreateReminderDialog extends StatefulWidget {
  const CreateReminderDialog({super.key});

  @override
  State<CreateReminderDialog> createState() => _CreateReminderDialogState();
}

class _CreateReminderDialogState extends State<CreateReminderDialog> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  TimeOfDay _selectedTime = const TimeOfDay(hour: 6, minute: 10);
  String _reminder = '1h';
  String _priority = 'medium';

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked =
        await showTimePicker(context: context, initialTime: _selectedTime);
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Criar Tarefa',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 16),

              // Campo de título
              TextField(
                controller: _titleController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
                decoration: InputDecoration(
                  labelText: 'Título',
                  labelStyle: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 16),

              // Campo de descrição
              TextField(
                controller: _descriptionController,
                style: TextStyle(color: isDark ? Colors.white : Colors.black),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Descrição',
                  labelStyle: TextStyle(
                    color: isDark ? Colors.white70 : Colors.grey[700],
                  ),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[100],
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                ),
              ),
              const SizedBox(height: 20),

              // Seletor de hora
              Row(
                children: [
                  const Icon(Icons.access_time, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () => _selectTime(context),
                    child: Text(
                      _selectedTime.format(context),
                      style: TextStyle(
                        fontSize: 16,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Lembrete
              Row(
                children: [
                  const Icon(Icons.notifications, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  Text(
                    'Me lembrar',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildReminderButton('24h', '24 horas antes', isDark),
                  _buildReminderButton('1h', '1 hora antes', isDark),
                  _buildReminderButton('15m', '15 min antes', isDark),
                ],
              ),
              const SizedBox(height: 20),

              // Prioridade
              Row(
                children: [
                  const Icon(Icons.flag, color: Colors.deepPurple),
                  const SizedBox(width: 8),
                  Text(
                    'Prioridade',
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _buildPriorityDot('low', Colors.green, isDark),
                  const SizedBox(width: 8),
                  _buildPriorityDot('medium', Colors.yellow, isDark),
                  const SizedBox(width: 8),
                  _buildPriorityDot('high', Colors.red, isDark),
                ],
              ),
              const SizedBox(height: 24),

              // Botão Criar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    Navigator.pop(context, {
                      'title': _titleController.text,
                      'description': _descriptionController.text,
                      'time': _selectedTime.format(context),
                      'reminder': _reminder,
                      'priority': _priority,
                    });
                  },
                  child: const Text(
                    'Criar',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReminderButton(String value, String label, bool isDark) {
    final bool selected = _reminder == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: Colors.deepPurple,
      backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
      labelStyle: TextStyle(
        color: selected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
      ),
      onSelected: (_) => setState(() => _reminder = value),
    );
  }

  Widget _buildPriorityDot(String value, Color color, bool isDark) {
    final bool selected = _priority == value;
    return GestureDetector(
      onTap: () => setState(() => _priority = value),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected ? Border.all(color: Colors.deepPurple, width: 3) : null,
        ),
      ),
    );
  }
}
