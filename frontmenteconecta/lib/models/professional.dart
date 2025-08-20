class Professional {
  final int id;
  final String name;
  final String email;
  final String specialization;

  Professional({required this.id, required this.name, required this.email, required this.specialization});

  factory Professional.fromJson(Map<String, dynamic> json) {
    return Professional(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      specialization: json['specialization'] ?? 'Não informado',
    );
  }
}