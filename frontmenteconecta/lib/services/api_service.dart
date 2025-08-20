
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../models/appointment.dart';
import '../models/user.dart';
import '../models/professional.dart';
import '../models/availability.dart';
import '../models/message.dart';

class ApiService {
  static const String BASE_URL = 'http://localhost:8080/api';

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } catch (e) {
      debugPrint('Error decoding JSON: $e');
      debugPrint('Response body: ${response.body}');
      throw Exception('Resposta do servidor em formato inválido.');
    }
  }

  Future<Map<String, dynamic>?> universalLogin(String email, String password) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/auth/universal-login'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (response.statusCode == 200) {
      return _decode(response);
    }
    return null;
  }

  Future<User?> registerStudent({
    required String name,
    required String email,
    required String password,
    required String course,
    required String shift,
    required String contact,
  }) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/auth/register'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'name': name, 'email': email, 'password': password,
        'course': course, 'shift': shift, 'contact': contact,
      }),
    );
    if (response.statusCode == 200) {
      return User.fromJson(_decode(response));
    }
    return null;
  }

  Future<Professional?> registerProfessional({
    required String name,
    required String email,
    required String password,
    required String specialization,
  }) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/auth/professional/register'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'name': name, 'email': email, 'password': password,
        'specialization': specialization,
      }),
    );
    if (response.statusCode == 200) {
      return Professional.fromJson(_decode(response));
    }
    return null;
  }

  Future<bool> createAvailabilities({
    required int professionalId,
    required String date,
    required String startTime,
    required String endTime,
    required int duration,
  }) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/availabilities/create-batch'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'professionalId': professionalId,
        'date': date,
        'startTime': startTime,
        'endTime': endTime,
        'slotDurationMinutes': duration,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> sendMessage({
    required int recipientId,
    required String senderName,
    required String content,
  }) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/messages'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'recipientId': recipientId,
        'senderName': senderName,
        'content': content,
      }),
    );
    return response.statusCode == 200;
  }

  Future<bool> cancelAppointmentByStudent(int appointmentId) async {
    final response = await http.delete(Uri.parse('$BASE_URL/appointments/by-student/$appointmentId'));
    return response.statusCode == 200;
  }

  Future<bool> cancelAppointmentByProfessional(int appointmentId) async {
    final response = await http.delete(Uri.parse('$BASE_URL/appointments/by-professional/$appointmentId'));
    return response.statusCode == 200;
  }

  Future<List<Availability>> getManageAvailabilities(int professionalId) async {
    final response = await http.get(Uri.parse('$BASE_URL/availabilities/manage/professional/$professionalId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      return body.map((dynamic item) => Availability.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar horários para gerenciamento');
    }
  }

  Future<bool> deleteAvailability(int availabilityId) async {
    final response = await http.delete(Uri.parse('$BASE_URL/availabilities/$availabilityId'));
    return response.statusCode == 200;
  }

  Future<List<Professional>> getProfessionals() async {
    final response = await http.get(Uri.parse('$BASE_URL/professionals'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      return body.map((dynamic item) => Professional.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar profissionais');
    }
  }

  Future<List<Appointment>> getProfessionalAppointments(int professionalId) async {
    final response = await http.get(Uri.parse('$BASE_URL/appointments/professional/$professionalId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      final validItems = body.where((item) => item['appointmentDate'] != null && item['status'] != null).toList();
      return validItems.map((dynamic item) => Appointment.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar agendamentos do profissional');
    }
  }

  Future<List<Message>> getProfessionalMessages(int professionalId) async {
    final response = await http.get(Uri.parse('$BASE_URL/messages/professional/$professionalId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      final validItems = body.where((item) => item['timestamp'] != null).toList();
      return validItems.map((dynamic item) => Message.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar mensagens do profissional');
    }
  }

  Future<List<Availability>> getAvailabilities(int professionalId) async {
    final response = await http.get(Uri.parse('$BASE_URL/availabilities/professional/$professionalId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      final validItems = body.where((item) => item['slotStart'] != null && item['slotEnd'] != null).toList();
      return validItems.map((dynamic item) => Availability.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar horários');
    }
  }

  Future<List<Message>> getUserMessages(int userId) async {
    final response = await http.get(Uri.parse('$BASE_URL/messages/user/$userId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      final validItems = body.where((item) => item['timestamp'] != null).toList();
      return validItems.map((dynamic item) => Message.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar mensagens');
    }
  }

  Future<List<Appointment>> getUserAppointments(int userId) async {
    final response = await http.get(Uri.parse('$BASE_URL/appointments/user/$userId'));
    if (response.statusCode == 200) {
      List<dynamic> body = _decode(response);
      final validItems = body.where((item) => item['appointmentDate'] != null && item['status'] != null).toList();
      return validItems.map((dynamic item) => Appointment.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao carregar agendamentos');
    }
  }

  Future<bool> scheduleAppointment({
    required int userId,
    required int professionalId,
    required int availabilityId,
    required String modality,
  }) async {
    final response = await http.post(
      Uri.parse('$BASE_URL/appointments/schedule'),
      headers: <String, String>{'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'userId': userId,
        'professionalId': professionalId,
        'availabilityId': availabilityId,
        'modality': modality,
      }),
    );
    return response.statusCode == 200;
  }
}