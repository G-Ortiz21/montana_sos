import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../role_selection/domain/app_role.dart';
import '../domain/chat_message.dart';
import '../domain/chat_repository.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository) : super(const ChatLoading()) {
    _subscription = _repository.watchMessages().listen(
      (messages) => emit(ChatLoaded(messages)),
      onError: (Object error, StackTrace stackTrace) {
        emit(ChatError(error.toString()));
      },
    );
  }

  final ChatRepository _repository;
  late final StreamSubscription<List<ChatMessage>> _subscription;

  Future<Result<void>> send(AppRole role, String content) {
    return _repository.send(role, content);
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
