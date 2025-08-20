class Message {
  final String senderName;
  final String content;
  final DateTime timestamp;
  Message({required this.senderName, required this.content, required this.timestamp});
  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      senderName: json['senderName'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}