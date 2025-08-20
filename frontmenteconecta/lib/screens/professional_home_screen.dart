import 'package:flutter/material.dart';
import '../models/professional.dart';
import 'manage_availability_screen.dart';
import 'professional_appointments_screen.dart';
import 'professional_messages_screen.dart';

class ProfessionalHomeScreen extends StatelessWidget {
  final Professional professional;
  const ProfessionalHomeScreen({super.key, required this.professional});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Painel Profissional')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bem-vindo(a),\n${professional.name}', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 32),
            _buildMenuButton(context, icon: Icons.calendar_month, label: 'Gerenciar Disponibilidade', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ManageAvailabilityScreen(professional: professional)))),
            const SizedBox(height: 16),
            _buildMenuButton(context, icon: Icons.group, label: 'Consultas Agendadas', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfessionalAppointmentsScreen(professional: professional)))),
            const SizedBox(height: 16),
            _buildMenuButton(context, icon: Icons.message, label: 'Recados', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ProfessionalMessagesScreen(professional: professional)))),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))]), child: Row(children: [Icon(icon, color: Colors.green.shade700, size: 30), const SizedBox(width: 20), Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)), const Spacer(), const Icon(Icons.arrow_forward_ios, color: Colors.grey)])));
  }
}
