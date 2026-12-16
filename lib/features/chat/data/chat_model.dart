import '../domain/chat_message.dart';

class ChatModel extends ChatMessage {
  const ChatModel({
    required super.id,
    required super.senderRole,
    required super.content,
    required super.isSystem,
    required super.createdAt,
  });

  factory ChatModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id == null) {
      throw const FormatException('El mensaje no tiene un id.');
    }

    return ChatModel(
      id: id.toString(),
      senderRole: json['sender_role'] as String,
      content: json['content'] as String,
      isSystem: json['is_system'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
