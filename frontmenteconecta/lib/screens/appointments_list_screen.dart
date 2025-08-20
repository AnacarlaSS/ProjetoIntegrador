import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';

class AppointmentsListScreen extends StatefulWidget {
  final int userId;
  // A alteração foi feita aqui, no construtor.
  const AppointmentsListScreen({super.key, required this.userId});

  @override
  State<AppointmentsListScreen> createState() => _AppointmentsListScreenState();
}

class _AppointmentsListScreenState extends State<AppointmentsListScreen> {
  late Future<List<Appointment>> futureAppointments;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    setState(() {
      futureAppointments = apiService.getUserAppointments(widget.userId);
    });
  }

  void _showScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Agendamento'),
        content: const Text('Deseja agendar um novo horário para o dia 20/09/2024 às 11:00?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              bool success = await apiService.scheduleAppointment(
                userId: widget.userId,
                professionalId: 1,
                availabilityId: 2,
                modality: 'Online',
              );
              Navigator.pop(context);
              if (success) {
                _loadAppointments();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Agendamento realizado!'), backgroundColor: Colors.green),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Falha ao agendar.'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus Agendamentos'),
      ),
      body: FutureBuilder<List<Appointment>>(
        future: futureAppointments,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum agendamento encontrado.'));
          } else {
            List<Appointment> appointments = snapshot.data!;
            return ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, index) {
                final appointment = appointments[index];
                final formattedDate = DateFormat('dd/MM/yyyy \'às\' HH:mm').format(appointment.appointmentDate);
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    leading: Icon(
                      appointment.status == 'CONFIRMED' ? Icons.check_circle : Icons.cancel,
                      color: appointment.status == 'CONFIRMED' ? Colors.green : Colors.grey,
                    ),
                    title: Text('Consulta com ${appointment.professionalName}'),
                    subtitle: Text('$formattedDate - ${appointment.modality}\nStatus: ${appointment.status}'),
                    isThreeLine: true,
                  ),
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showScheduleDialog,
        tooltip: 'Agendar Consulta',
        child: const Icon(Icons.add),
      ),
    );
  }
}
