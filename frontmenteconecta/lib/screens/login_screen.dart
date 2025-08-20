import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/professional.dart';
import '../services/api_service.dart';
import 'home_screen.dart';
import 'professional_home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _apiService = ApiService();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.universalLogin(_emailController.text, _passwordController.text);

      if (response != null && mounted) {
        final userType = response['userType'];
        final userData = response['user'];

        if (userType == 'aluno') {
          final user = User.fromJson(userData);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => HomeScreen(user: user)));
        } else if (userType == 'profissional') {
          final prof = Professional.fromJson(userData);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProfessionalHomeScreen(professional: prof)));
        } else {
          _showError('Tipo de usuário desconhecido.');
        }
      } else {
        _showError('E-mail ou senha inválidos.');
      }
    } catch (e) {
      _showError('Falha na conexão. Tente novamente.');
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
      appBar: AppBar(title: const Text('Login - Mente Conecta')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("Bem-vindo(a)!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'E-mail'), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Senha'), obscureText: true),
            const SizedBox(height: 24),
            _isLoading ? const CircularProgressIndicator() : ElevatedButton(onPressed: _login, child: const Text('Entrar')),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen())),
              child: const Text('Não tem uma conta? Cadastre-se'),
            ),
          ],
        ),
      ),
    );
  }
}

