import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/professional.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'professional_home_screen.dart';

enum UserType { aluno, profissional }

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _courseController = TextEditingController();
  final _shiftController = TextEditingController();
  final _contactController = TextEditingController();
  final _specializationController = TextEditingController();

  final _apiService = ApiService();
  bool _isLoading = false;
  UserType _selectedUserType = UserType.aluno;

  void _register() async {
    setState(() => _isLoading = true);
    try {
      if (_selectedUserType == UserType.aluno) {
        User? user = await _apiService.registerStudent(
          name: _nameController.text, email: _emailController.text, password: _passwordController.text,
          course: _courseController.text, shift: _shiftController.text, contact: _contactController.text,
        );
        if (user != null && mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen(user: user)));
        } else {
          _showError('Falha no cadastro de aluno.');
        }
      } else {
        Professional? prof = await _apiService.registerProfessional(
          name: _nameController.text, email: _emailController.text, password: _passwordController.text,
          specialization: _specializationController.text,
        );
        if (prof != null && mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProfessionalHomeScreen(professional: prof)));
        } else {
          _showError('Falha no cadastro de profissional.');
        }
      }
    } catch (e) {
      _showError('Falha na conexão.');
    } finally {
      if(mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cadastro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SegmentedButton<UserType>(
              segments: const <ButtonSegment<UserType>>[
                ButtonSegment<UserType>(value: UserType.aluno, label: Text('Sou Aluno')),
                ButtonSegment<UserType>(value: UserType.profissional, label: Text('Sou Profissional')),
              ],
              selected: <UserType>{_selectedUserType},
              onSelectionChanged: (newSelection) => setState(() => _selectedUserType = newSelection.first),
            ),
            const SizedBox(height: 24),
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nome Completo')),
            const SizedBox(height: 16),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'E-mail'), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Senha'), obscureText: true),
            const SizedBox(height: 16),

            if (_selectedUserType == UserType.aluno) ...[
              TextField(controller: _courseController, decoration: const InputDecoration(labelText: 'Curso')),
              const SizedBox(height: 16),
              TextField(controller: _shiftController, decoration: const InputDecoration(labelText: 'Turno')),
              const SizedBox(height: 16),
              TextField(controller: _contactController, decoration: const InputDecoration(labelText: 'Contato (Telefone)'), keyboardType: TextInputType.phone),
            ] else ...[
              TextField(controller: _specializationController, decoration: const InputDecoration(labelText: 'Especialização')),
            ],

            const SizedBox(height: 24),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _register, child: const Text('Cadastrar')),
          ],
        ),
      ),
    );
  }
}
