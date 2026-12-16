import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../../core/result.dart';
import '../../role_selection/domain/app_role.dart';
import '../domain/chat_message.dart';
import '../domain/chat_repository.dart';
import 'chat_cubit.dart';
import 'chat_state.dart';

class ChatView extends StatelessWidget {
  const ChatView({required this.role, super.key});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChatCubit(getIt<ChatRepository>()),
      child: _ChatContent(role: role),
    );
  }
}

class _ChatContent extends StatefulWidget {
  const _ChatContent({required this.role});

  final AppRole role;

  @override
  State<_ChatContent> createState() => _ChatContentState();
}

class _ChatContentState extends State<_ChatContent> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final content = _messageController.text.trim();
    if (content.isEmpty) return;

    final result = await context.read<ChatCubit>().send(widget.role, content);
    if (!mounted) return;

    switch (result) {
      case Success<void>():
        _messageController.clear();
      case Failure<void>(:final message):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo enviar el mensaje: $message')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              return switch (state) {
                ChatLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ChatLoaded(:final messages) => _MessageList(
                  messages: messages,
                  role: widget.role,
                ),
                ChatError(:final message) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('No se pudo cargar el chat: $message'),
                  ),
                ),
              };
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Escribe un mensaje...',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  onPressed: _sendMessage,
                  tooltip: 'Enviar mensaje',
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MessageList extends StatelessWidget {
  const _MessageList({required this.messages, required this.role});

  final List<ChatMessage> messages;
  final AppRole role;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return const Center(child: Text('Aún no hay mensajes.'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isOwnMessage = message.senderRole == role.name;
        final colorScheme = Theme.of(context).colorScheme;
        final backgroundColor = message.isSystem
            ? colorScheme.tertiaryContainer
            : isOwnMessage
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerHighest;
        final textColor = message.isSystem
            ? colorScheme.onTertiaryContainer
            : isOwnMessage
            ? colorScheme.onPrimaryContainer
            : colorScheme.onSurface;

        return Align(
          alignment: message.isSystem
              ? Alignment.center
              : isOwnMessage
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.8,
            ),
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: message.isSystem || isOwnMessage
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                children: [
                  if (!message.isSystem)
                    Text(
                      _roleLabel(message.senderRole),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  Text(
                    message.content,
                    textAlign: message.isSystem ? TextAlign.center : null,
                    style: TextStyle(
                      color: textColor,
                      fontStyle: message.isSystem ? FontStyle.italic : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _roleLabel(String senderRole) {
    return switch (senderRole) {
      'andinista' => 'Andinista',
      'rescatista' => 'Rescatista',
      _ => senderRole,
    };
  }
}
