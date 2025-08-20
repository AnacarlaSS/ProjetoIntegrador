import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';

class AppointmentsHistoryScreen extends StatefulWidget {
  final User user;
  const AppointmentsHistoryScreen({super.key, required this.user});

  @override
  State<AppointmentsHistoryScreen> createState() => _AppointmentsHistoryScreenState();
}

class _AppointmentsHistoryScreenState extends State<AppointmentsHistoryScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _appointmentsFuture = _apiService.getUserAppointments(widget.user.id);
  }

  void _cancelAppointment(int appointmentId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Cancelar consulta'),
      content: const Text('Tem certeza que deseja cancelar esta consulta?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Não')),
        ElevatedButton(onPressed: () async {
          await _apiService.cancelAppointmentByStudent(appointmentId);
          Navigator.pop(ctx);
          setState(() {
            _appointmentsFuture = _apiService.getUserAppointments(widget.user.id);
          });
        }, child: const Text('Sim, cancelar')),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Acompanhamento'),
          bottom: const TabBar(tabs: [Tab(text: 'Consultas Marcadas'), Tab(text: 'Consultas Anteriores')]),
        ),
        body: FutureBuilder<List<Appointment>>(
          future: _appointmentsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return const Center(child: Text('Erro ao carregar histórico.'));
            if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('Nenhum agendamento.'));

            final now = DateTime.now();
            final upcoming = snapshot.data!.where((a) => a.appointmentDate.isAfter(now) && a.status == 'CONFIRMED').toList();
            final past = snapshot.data!.where((a) => a.appointmentDate.isBefore(now) || a.status != 'CONFIRMED').toList();

            return TabBarView(
              children: [
                _buildAppointmentList(upcoming, isUpcoming: true),
                _buildAppointmentList(past, isUpcoming: false),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppointmentList(List<Appointment> appointments, {required bool isUpcoming}) {
    if (appointments.isEmpty) return Center(child: Text(isUpcoming ? 'Nenhuma consulta marcada.' : 'Nenhuma consulta anterior.'));
    return ListView.builder(
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return Card(
          margin: const EdgeInsets.all(16),
          child: InkWell(
            onTap: isUpcoming ? () => _cancelAppointment(appointment.id) : null,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Consulta ${appointment.modality}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.person, size: 16), const SizedBox(width: 8), Text(appointment.professionalName)]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.calendar_today, size: 16), const SizedBox(width: 8), Text(DateFormat("dd/MM/yyyy 'às' HH:mm").format(appointment.appointmentDate))]),
                  const SizedBox(height: 8),
                  Row(children: [const Icon(Icons.info_outline, size: 16), const SizedBox(width: 8), Text('Status: ${appointment.status}')]),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}