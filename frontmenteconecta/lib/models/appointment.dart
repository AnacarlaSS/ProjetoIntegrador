import 'dart:convert';

class Appointment {
  final int id;
  final DateTime appointmentDate;
  final String status;
  final String modality;
  final String professionalName;
  final String studentName;
  final int studentId; // Campo adicionado

  Appointment({
    required this.id,
    required this.appointmentDate,
    required this.status,
    required this.modality,
    required this.professionalName,
    required this.studentName,
    required this.studentId,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    String profName = 'Profissional';
    if (json['professional'] != null && json['professional']['name'] != null) {
      profName = json['professional']['name'];
    }

    String studName = 'Aluno(a)';
    int studId = 0;
    if (json['user'] != null && json['user']['name'] != null) {
      studName = json['user']['name'];
      studId = json['user']['id'];
    }

    return Appointment(
      id: json['id'],
      appointmentDate: DateTime.parse(json['appointmentDate']),
      status: json['status'],
      modality: json['modality'] ?? 'N/A',
      professionalName: profName,
      studentName: studName,
      studentId: studId,
    );
  }
}
