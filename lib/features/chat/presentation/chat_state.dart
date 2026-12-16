import 'package:equatable/equatable.dart';

import '../domain/chat_message.dart';

sealed class ChatState extends Equatable {
  const ChatState();
}

final class ChatLoading extends ChatState {
  const ChatLoading();

  @override
  List<Object?> get props => [];
}

final class ChatLoaded extends ChatState {
  ChatLoaded(List<ChatMessage> messages)
    : messages = List.unmodifiable(messages);

  final List<ChatMessage> messages;

  @override
  List<Object?> get props => [messages];
}

final class ChatError extends ChatState {
  const ChatError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
