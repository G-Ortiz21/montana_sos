import '../../../core/result.dart';
import '../../role_selection/domain/app_role.dart';
import 'chat_message.dart';

abstract interface class ChatRepository {
  Stream<List<ChatMessage>> watchMessages();

  Future<Result<void>> send(AppRole role, String content);

  Future<Result<void>> sendSystem(String content);
}
