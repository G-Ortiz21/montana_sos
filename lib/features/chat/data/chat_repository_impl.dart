import '../../../core/result.dart';
import '../../role_selection/domain/app_role.dart';
import '../domain/chat_message.dart';
import '../domain/chat_repository.dart';
import 'chat_remote_data_source.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._dataSource);

  final ChatRemoteDataSource _dataSource;

  @override
  Stream<List<ChatMessage>> watchMessages() {
    return _dataSource.watchMessages();
  }

  @override
  Future<Result<void>> send(AppRole role, String content) async {
    try {
      await _dataSource.send(role, content);
      return const Success<void>(null);
    } on Exception catch (error) {
      return Failure<void>(error.toString());
    }
  }

  @override
  Future<Result<void>> sendSystem(String content) async {
    try {
      await _dataSource.sendSystem(content);
      return const Success<void>(null);
    } on Exception catch (error) {
      return Failure<void>(error.toString());
    }
  }
}
