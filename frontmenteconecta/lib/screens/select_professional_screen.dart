import 'package:flutter/material.dart';
import '../models/professional.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import 'scheduling_screen.dart';

class SelectProfessionalScreen extends StatefulWidget {
  final User user;
  const SelectProfessionalScreen({super.key, required this.user});

  @override
  State<SelectProfessionalScreen> createState() => _SelectProfessionalScreenState();
}

class _SelectProfessionalScreenState extends State<SelectProfessionalScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Professional>> _professionalsFuture;

  @override
  void initState() {
    super.initState();
    _professionalsFuture = _apiService.getProfessionals();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escolha um Profissional')),
      body: FutureBuilder<List<Professional>>(
        future: _professionalsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Erro ao carregar profissionais.'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Nenhum profissional disponível no momento.'));
          }

          final professionals = snapshot.data!;
          return ListView.builder(
            itemCount: professionals.length,
            itemBuilder: (context, index) {
              final professional = professionals[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(professional.name),
                  subtitle: Text(professional.specialization),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => SchedulingScreen(
                          user: widget.user,
                          professional: professional,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

