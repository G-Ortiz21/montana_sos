import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result.dart';
import '../domain/fall_event_repository.dart';

class FallEventRepositoryImpl implements FallEventRepository {
  FallEventRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Future<Result<void>> save({
    double? lat,
    double? lng,
    required String status,
  }) async {
    try {
      await _client.from('fall_events').insert({
        'lat': lat,
        'lng': lng,
        'status': status,
      });
      return const Success<void>(null);
    } on Exception catch (error) {
      return Failure<void>(error.toString());
    }
  }
}
