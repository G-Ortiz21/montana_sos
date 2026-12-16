import '../../../core/result.dart';
import 'location_permission_status.dart';
import 'position_data.dart';

abstract interface class LocationRepository {
  Future<LocationPermissionStatus> requestPermission();

  Future<Result<PositionData>> getCurrent();

  Future<Result<void>> save(PositionData position);

  PositionData? get lastKnown;
}
