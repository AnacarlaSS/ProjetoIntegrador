import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/professional.dart';
import '../models/availability.dart';
import '../services/api_service.dart';

class ManageAvailabilityScreen extends StatefulWidget {
  final Professional professional;
  const ManageAvailabilityScreen({super.key, required this.professional});

  @override
  State<ManageAvailabilityScreen> createState() => _ManageAvailabilityScreenState();
}

class _ManageAvailabilityScreenState extends State<ManageAvailabilityScreen> {
  final ApiService _apiService = ApiService();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  int _duration = 30;
  bool _isLoading = false;
  Future<List<Availability>>? _availabilitiesFuture;

  @override
  void initState() {
    super.initState();
    _loadAvailabilities(_selectedDate);
  }

  void _loadAvailabilities(DateTime date) {
    setState(() {
      _availabilitiesFuture = _apiService.getManageAvailabilities(widget.professional.id)
          .then((all) => all.where((a) => DateFormat('yyyy-MM-dd').format(a.startTime) == DateFormat('yyyy-MM-dd').format(date)).toList());
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(context: context, initialDate: _selectedDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadAvailabilities(picked);
    }
  }

  Future<void> _selectTime(BuildContext context, bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() => isStartTime ? _startTime = picked : _endTime = picked);
    }
  }

  void _createSlots() async {
    if (_startTime == null || _endTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Por favor, preencha todos os campos.'), backgroundColor: Colors.orange));
      return;
    }
    setState(() => _isLoading = true);
    bool success = await _apiService.createAvailabilities(
      professionalId: widget.professional.id,
      date: DateFormat('yyyy-MM-dd').format(_selectedDate),
      startTime: '${_startTime!.hour.toString().padLeft(2, '0')}:${_startTime!.minute.toString().padLeft(2, '0')}',
      endTime: '${_endTime!.hour.toString().padLeft(2, '0')}:${_endTime!.minute.toString().padLeft(2, '0')}',
      duration: _duration,
    );
    setState(() => _isLoading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Horários criados com sucesso!'), backgroundColor: Colors.green));
      _loadAvailabilities(_selectedDate);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Falha ao criar horários.'), backgroundColor: Colors.red));
    }
  }

  void _deleteAvailability(int id) async {
    bool success = await _apiService.deleteAvailability(id);
    if (success && mounted) {
      _loadAvailabilities(_selectedDate);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Não foi possível excluir o horário.'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gerenciar Disponibilidade')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Criar novos horários', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ListTile(leading: const Icon(Icons.calendar_today), title: Text('Data: ${DateFormat('dd/MM/yyyy').format(_selectedDate)}'), onTap: () => _selectDate(context)),
            Row(
              children: [
                Expanded(child: ListTile(leading: const Icon(Icons.access_time), title: Text(_startTime == null ? 'Início' : _startTime!.format(context)), onTap: () => _selectTime(context, true))),
                Expanded(child: ListTile(leading: const Icon(Icons.access_time_filled), title: Text(_endTime == null ? 'Fim' : _endTime!.format(context)), onTap: () => _selectTime(context, false))),
              ],
            ),
            ListTile(
              leading: const Icon(Icons.timelapse),
              title: const Text('Duração da consulta'),
              trailing: DropdownButton<int>(
                value: _duration,
                items: [30, 45, 60].map((int value) => DropdownMenuItem<int>(value: value, child: Text('$value min'))).toList(),
                onChanged: (int? newValue) => setState(() => _duration = newValue!),
              ),
            ),
            const SizedBox(height: 16),
            _isLoading ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: _createSlots, child: const Text('Criar Horários')),
            const Divider(height: 40),
            Text('Horários Cadastrados para ${DateFormat('dd/MM/yyyy').format(_selectedDate)}', style: Theme.of(context).textTheme.titleLarge),
            SizedBox(
              height: 300, // Altura fixa para a lista
              child: FutureBuilder<List<Availability>>(
                future: _availabilitiesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Nenhum horário para a data selecionada.'));

                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      final slot = snapshot.data![index];
                      return ListTile(
                        title: Text('${DateFormat('HH:mm').format(slot.startTime)} - ${DateFormat('HH:mm').format(slot.endTime)}'),
                        trailing: slot.isAvailable
                            ? IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteAvailability(slot.id))
                            : const Chip(label: Text('Agendado'), backgroundColor: Colors.amber),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
