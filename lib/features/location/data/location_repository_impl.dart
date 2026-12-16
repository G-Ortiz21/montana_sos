import 'package:geolocator/geolocator.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/result.dart';
import '../domain/location_permission_status.dart';
import '../domain/location_repository.dart';
import '../domain/position_data.dart';

class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._client);

  final SupabaseClient _client;
  PositionData? _lastKnown;

  @override
  PositionData? get lastKnown => _lastKnown;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return switch (permission) {
        LocationPermission.always || LocationPermission.whileInUse =>
          LocationPermissionStatus.granted,
        _ => LocationPermissionStatus.denied,
      };
    } on Exception {
      return LocationPermissionStatus.denied;
    }
  }

  @override
  Future<Result<PositionData>> getCurrent() async {
    try {
      final position = await Geolocator.getCurrentPosition();
      final positionData = PositionData(
        lat: position.latitude,
        lng: position.longitude,
        altitude: position.altitude,
      );
      _lastKnown = positionData;
      return Success(positionData);
    } on Exception catch (error) {
      return Failure(error.toString());
    }
  }

  @override
  Future<Result<void>> save(PositionData position) async {
    try {
      await _client.from('positions').insert({
        'lat': position.lat,
        'lng': position.lng,
        'altitude': position.altitude,
      });
      return const Success<void>(null);
    } on Exception catch (error) {
      return Failure<void>(error.toString());
    }
  }
}
