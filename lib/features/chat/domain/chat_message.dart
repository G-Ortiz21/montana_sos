import 'package:equatable/equatable.dart';

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.id,
    required this.senderRole,
    required this.content,
    required this.isSystem,
    required this.createdAt,
  });

  final String id;
  final String senderRole;
  final String content;
  final bool isSystem;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, senderRole, content, isSystem, createdAt];
}
