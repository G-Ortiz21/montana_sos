import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result.dart';
import '../domain/fall_event.dart';
import '../domain/fall_event_repository.dart';

class FallEventRepositoryImpl implements FallEventRepository {
  FallEventRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Stream<FallEvent> watchNewEvents() async* {
    final knownIds = <String>{};
    var isInitialSnapshot = true;

    await for (final rows in _client
        .from('fall_events')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)) {
      if (isInitialSnapshot) {
        knownIds.addAll(rows.map(_eventId));
        isInitialSnapshot = false;
        continue;
      }

      for (final row in rows) {
        if (knownIds.add(_eventId(row)) && row['status'] == 'no_response') {
          yield _eventFromJson(row);
        }
      }
    }
  }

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

  String _eventId(Map<String, dynamic> row) {
    final id = row['id'];
    if (id == null) {
      throw const FormatException('El evento de caída no tiene id.');
    }
    return id.toString();
  }

  FallEvent _eventFromJson(Map<String, dynamic> row) {
    final id = _eventId(row);
    final createdAtValue = row['created_at'];
    final createdAt = switch (createdAtValue) {
      DateTime dateTime => dateTime,
      String value => DateTime.parse(value),
      _ => throw const FormatException(
        'El evento de caída no tiene created_at válido.',
      ),
    };

    return FallEvent(
      id: id,
      status: row['status'] as String,
      createdAt: createdAt,
      lat: (row['lat'] as num?)?.toDouble(),
      lng: (row['lng'] as num?)?.toDouble(),
    );
  }
}
