import 'package:flutter/material.dart';
import '../models/user.dart';
import 'select_professional_screen.dart'; // Alterado para a nova tela de seleção
import 'messages_screen.dart';
import 'appointments_history_screen.dart';

class HomeScreen extends StatelessWidget {
  final User user;
  const HomeScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Atendimento Psicológico')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(height: 150, decoration: BoxDecoration(color: Colors.green.shade300, borderRadius: BorderRadius.circular(12)), child: const Center(child: Text('Banner', style: TextStyle(color: Colors.white, fontSize: 24)))),
            const SizedBox(height: 24),
            // ATUALIZADO: Navega para a tela de seleção de profissional
            _buildMenuButton(context, icon: Icons.calendar_today, label: 'Agendamento', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => SelectProfessionalScreen(user: user)))),
            const SizedBox(height: 16),
            _buildMenuButton(context, icon: Icons.message, label: 'Recados', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => MessagesScreen(user: user)))),
            const SizedBox(height: 16),
            _buildMenuButton(context, icon: Icons.history, label: 'Acompanhamento', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => AppointmentsHistoryScreen(user: user)))),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(onTap: onTap, child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 5, offset: const Offset(0, 2))]), child: Row(children: [Icon(icon, color: Colors.green.shade700, size: 30), const SizedBox(width: 20), Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)), const Spacer(), const Icon(Icons.arrow_forward_ios, color: Colors.grey)])));
  }
}
