import 'package:supabase_flutter/supabase_flutter.dart';

import '../../location/domain/position_data.dart';
import '../domain/position_repository.dart';

class PositionRepositoryImpl implements PositionRepository {
  PositionRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Stream<PositionData?> watchLast() {
    return _client
        .from('positions')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(1)
        .map((rows) {
          if (rows.isEmpty) return null;
          final row = rows.first;
          return PositionData(
            lat: (row['lat'] as num).toDouble(),
            lng: (row['lng'] as num).toDouble(),
            altitude: (row['altitude'] as num).toDouble(),
          );
        });
  }
}
