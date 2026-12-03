class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.userId,
    required this.senderName,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String senderName;
  final String body;
  final DateTime createdAt;

  factory ChatMessage.fromMap(Map<String, dynamic> m) => ChatMessage(
    id: m['id'] as String,
    userId: m['user_id'] as String,
    senderName: m['sender_name'] as String,
    body: m['body'] as String,
    createdAt: DateTime.parse(m['created_at'] as String).toLocal(),
  );
}// Chat Message Model Placeholder
