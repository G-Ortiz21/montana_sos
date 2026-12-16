import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/chat/data/chat_model.dart';
import 'package:montana_sos/features/chat/domain/chat_message.dart';
import 'package:montana_sos/features/chat/domain/chat_repository.dart';
import 'package:montana_sos/features/chat/presentation/chat_cubit.dart';
import 'package:montana_sos/features/chat/presentation/chat_state.dart';
import 'package:montana_sos/features/role_selection/domain/app_role.dart';

void main() {
  test('ChatModel parses a database row', () {
    final message = ChatModel.fromJson({
      'id': 42,
      'sender_role': 'rescatista',
      'content': '¿Necesitas ayuda?',
      'is_system': false,
      'created_at': '2026-12-16T20:00:00.000Z',
    });

    expect(message.id, '42');
    expect(message.senderRole, 'rescatista');
    expect(message.content, '¿Necesitas ayuda?');
    expect(message.isSystem, isFalse);
    expect(message.createdAt, DateTime.utc(2026, 12, 16, 20));
  });

  test(
    'ChatCubit emits stream data and errors, then cancels on close',
    () async {
      final controller = StreamController<List<ChatMessage>>();
      final cubit = ChatCubit(_FakeChatRepository(controller.stream));
      expect(cubit.state, isA<ChatLoading>());

      final stateExpectation = expectLater(
        cubit.stream,
        emitsInOrder([
          isA<ChatLoaded>().having(
            (state) => state.messages,
            'messages',
            hasLength(1),
          ),
          isA<ChatError>().having(
            (state) => state.message,
            'message',
            contains('falló'),
          ),
        ]),
      );
      controller.add([
        ChatMessage(
          id: '1',
          senderRole: 'andinista',
          content: 'Hola',
          isSystem: false,
          createdAt: DateTime.utc(2026),
        ),
      ]);
      controller.addError(Exception('falló'));
      await stateExpectation;

      await cubit.close();
      expect(controller.hasListener, isFalse);
      await controller.close();
    },
  );
}

class _FakeChatRepository implements ChatRepository {
  _FakeChatRepository(this.messages);

  final Stream<List<ChatMessage>> messages;

  @override
  Stream<List<ChatMessage>> watchMessages() => messages;

  @override
  Future<Result<void>> send(AppRole role, String content) async {
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> sendSystem(String content) async {
    return const Success<void>(null);
  }
}
