import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/professional.dart';
import '../models/message.dart';
import '../services/api_service.dart';

class ProfessionalMessagesScreen extends StatelessWidget {
  final Professional professional;
  const ProfessionalMessagesScreen({super.key, required this.professional});

  @override
  Widget build(BuildContext context) {
    final ApiService apiService = ApiService();
    return Scaffold(
      appBar: AppBar(title: const Text('Recados')),
      body: FutureBuilder<List<Message>>(
        future: apiService.getProfessionalMessages(professional.id),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar recados.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum recado.'));
          }

          final messages = snapshot.data!;
          return ListView.builder(
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final message = messages[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: CircleAvatar(child: Text(message.senderName[0])),
                  title: Text(message.senderName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(message.content),
                  trailing: Text(DateFormat('dd/MM\nHH:mm').format(message.timestamp), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
