class Availability {
  final int id;
  final DateTime startTime;
  final DateTime endTime;
  final bool isAvailable;

  Availability({required this.id, required this.startTime, required this.endTime, required this.isAvailable});

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      id: json['id'],
      startTime: DateTime.parse(json['slotStart']),
      endTime: DateTime.parse(json['slotEnd']),
      isAvailable: json['available'],
    );
  }
}