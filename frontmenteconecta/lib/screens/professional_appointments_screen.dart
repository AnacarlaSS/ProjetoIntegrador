import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/professional.dart';
import '../models/appointment.dart';
import '../services/api_service.dart';

class ProfessionalAppointmentsScreen extends StatefulWidget {
  final Professional professional;
  const ProfessionalAppointmentsScreen({super.key, required this.professional});

  @override
  State<ProfessionalAppointmentsScreen> createState() => _ProfessionalAppointmentsScreenState();
}

class _ProfessionalAppointmentsScreenState extends State<ProfessionalAppointmentsScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Appointment>> _appointmentsFuture;

  @override
  void initState() {
    super.initState();
    _appointmentsFuture = _apiService.getProfessionalAppointments(widget.professional.id);
  }

  void _sendMessageDialog(int studentId, String studentName) {
    final messageController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Enviar recado para $studentName'),
        content: TextField(
          controller: messageController,
          decoration: const InputDecoration(
            hintText: 'Digite sua mensagem aqui (ex: link da chamada)',
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (messageController.text.isEmpty) return;
              bool success = await _apiService.sendMessage(
                recipientId: studentId,
                senderName: widget.professional.name,
                content: messageController.text,
              );
              Navigator.pop(ctx);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mensagem enviada!'), backgroundColor: Colors.green));
              } else if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Falha ao enviar mensagem.'), backgroundColor: Colors.red));
              }
            },
            child: const Text('Enviar'),
          ),
        ],
      ),
    );
  }

  void _cancelAppointment(int appointmentId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Cancelar consulta'),
      content: const Text('Tem certeza? O aluno será notificado.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Não')),
        ElevatedButton(onPressed: () async {
          await _apiService.cancelAppointmentByProfessional(appointmentId);
          Navigator.pop(ctx);
          setState(() {
            _appointmentsFuture = _apiService.getProfessionalAppointments(widget.professional.id);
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
          title: const Text('Consultas Agendadas'),
          bottom: const TabBar(tabs: [Tab(text: 'Consultas Marcadas'), Tab(text: 'Consultas Anteriores')]),
        ),
        body: FutureBuilder<List<Appointment>>(
          future: _appointmentsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Erro ao carregar consultas: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Nenhuma consulta agendada.'));
            }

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
    if (appointments.isEmpty) {
      return Center(child: Text(isUpcoming ? 'Nenhuma consulta marcada.' : 'Nenhuma consulta anterior.'));
    }
    return ListView.builder(
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 8.0, left: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Consulta com ${appointment.studentName}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Data: ${DateFormat('dd/MM/yyyy HH:mm').format(appointment.appointmentDate)}'),
                Text('Modalidade: ${appointment.modality}'),
                Text('Status: ${appointment.status}'),
                if (isUpcoming)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.message_outlined, color: Colors.blue),
                        tooltip: 'Enviar Recado',
                        onPressed: () => _sendMessageDialog(appointment.studentId, appointment.studentName),
                      ),
                      IconButton(
                        icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                        tooltip: 'Cancelar Consulta',
                        onPressed: () => _cancelAppointment(appointment.id),
                      ),
                    ],
                  )
              ],
            ),
          ),
        );
      },
    );
  }
}
