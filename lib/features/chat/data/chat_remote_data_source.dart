import 'package:supabase_flutter/supabase_flutter.dart';

import '../../role_selection/domain/app_role.dart';
import 'chat_model.dart';

class ChatRemoteDataSource {
  ChatRemoteDataSource(this._client);

  final SupabaseClient _client;

  Stream<List<ChatModel>> watchMessages() {
    return _client
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at')
        .map(
          (rows) => rows.map(ChatModel.fromJson).toList(growable: false),
        );
  }

  Future<void> send(AppRole role, String content) {
    return _client.from('messages').insert({
      'sender_role': role.name,
      'content': content,
      'is_system': false,
    });
  }

  Future<void> sendSystem(String content) {
    return _client.from('messages').insert({
      'sender_role': 'sistema',
      'content': content,
      'is_system': true,
    });
  }
}
