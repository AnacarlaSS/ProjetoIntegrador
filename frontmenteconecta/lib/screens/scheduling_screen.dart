import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';
import '../models/user.dart';
import '../models/availability.dart';
import '../models/professional.dart';
import '../services/api_service.dart';

class SchedulingScreen extends StatefulWidget {
  final User user;
  final Professional professional; // Agora recebe o profissional
  const SchedulingScreen({super.key, required this.user, required this.professional});

  @override
  State<SchedulingScreen> createState() => _SchedulingScreenState();
}

class _SchedulingScreenState extends State<SchedulingScreen> {
  final ApiService _apiService = ApiService();
  late Future<Map<String, Map<String, List<Availability>>>> _groupedAvailabilities;
  int? _expandedSlotId;
  String _selectedModality = 'Online';

  @override
  void initState() {
    super.initState();
    _groupedAvailabilities = _fetchAndGroupAvailabilities();
  }

  Future<Map<String, Map<String, List<Availability>>>> _fetchAndGroupAvailabilities() async {
    // Agora busca os horários do profissional específico que foi passado para a tela
    final availabilities = await _apiService.getAvailabilities(widget.professional.id);

    final byDay = groupBy(availabilities, (Availability a) => DateFormat('yyyy-MM-dd').format(a.startTime));

    Map<String, Map<String, List<Availability>>> byDayAndTurn = {};
    byDay.forEach((day, slots) {
      final byTurn = groupBy(slots, (Availability s) => s.startTime.hour < 12 ? 'MATUTINO' : 'VESPERTINO');
      byDayAndTurn[day] = byTurn;
    });
    return byDayAndTurn;
  }

  void _schedule(Availability slot) async {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Confirmar agendamento'),
      content: Text('Deseja agendar com ${widget.professional.name} para ${DateFormat("dd/MM 'às' HH:mm").format(slot.startTime)} (${_selectedModality})?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        ElevatedButton(onPressed: () async {
          bool success = await _apiService.scheduleAppointment(
              userId: widget.user.id,
              professionalId: widget.professional.id,
              availabilityId: slot.id,
              modality: _selectedModality
          );
          Navigator.pop(ctx);
          if(success && mounted) {
            showDialog(context: context, builder: (ctx) => AlertDialog(
                title: const Text('Consulta agendada!'),
                content: const Text('Um comprovante será enviado para o seu e-mail.'),
                actions: [TextButton(onPressed: () {Navigator.pop(ctx); Navigator.pop(context);}, child: const Text('OK'))]
            ));
          }
        }, child: const Text('OK')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final weekdays = _getWeekdays();
    return DefaultTabController(
      length: weekdays.length,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Agendar com ${widget.professional.name}'),
          bottom: TabBar(
            isScrollable: true,
            tabs: weekdays.map((day) => Tab(text: DateFormat('E dd/MM', 'pt_BR').format(day))).toList(),
          ),
        ),
        body: FutureBuilder<Map<String, Map<String, List<Availability>>>>(
          future: _groupedAvailabilities,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return Center(child: Text('Erro ao carregar horários: ${snapshot.error}'));
            if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Nenhum horário disponível.'));

            final data = snapshot.data!;
            return TabBarView(
              children: weekdays.map((day) {
                final dayKey = DateFormat('yyyy-MM-dd').format(day);
                final dayData = data[dayKey];
                if (dayData == null) return Center(child: Text('Sem horários para ${DateFormat("dd/MM").format(day)}.'));

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: dayData.entries.length,
                  itemBuilder: (context, index) {
                    final entry = dayData.entries.elementAt(index);
                    final turn = entry.key;
                    final slots = entry.value;
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ExpansionTile(
                        title: Text(turn, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                        backgroundColor: turn == 'MATUTINO' ? Colors.green.shade400 : Colors.orange.shade400,
                        collapsedIconColor: Colors.white,
                        iconColor: Colors.white,
                        children: slots.map((slot) {
                          return Container(
                            color: Colors.white,
                            child: Column(
                              children: [
                                ListTile(
                                  title: Text('${DateFormat('HH:mm').format(slot.startTime)} - ${DateFormat('HH:mm').format(slot.endTime)}'),
                                  trailing: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Disponível'), SizedBox(width: 8), Icon(Icons.circle, color: Colors.green, size: 14)]),
                                  onTap: () => setState(() => _expandedSlotId = _expandedSlotId == slot.id ? null : slot.id),
                                ),
                                if (_expandedSlotId == slot.id)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                          children: [
                                            ChoiceChip(label: const Text('Presencial'), selected: _selectedModality == 'Presencial', onSelected: (val) => setState(() => _selectedModality = 'Presencial')),
                                            ChoiceChip(label: const Text('Online'), selected: _selectedModality == 'Online', onSelected: (val) => setState(() => _selectedModality = 'Online')),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ElevatedButton(onPressed: () => _schedule(slot), child: const Text('AGENDAR')),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                );
              }).toList(),
            );
          },
        ),
      ),
    );
  }

  List<DateTime> _getWeekdays() {
    List<DateTime> weekdays = [];
    DateTime runner = DateTime.now();
    while (weekdays.length < 5) {
      if (runner.weekday != DateTime.saturday && runner.weekday != DateTime.sunday) {
        weekdays.add(runner);
      }
      runner = runner.add(const Duration(days: 1));
    }
    return weekdays;
  }
}
