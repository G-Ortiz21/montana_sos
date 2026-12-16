import 'package:flutter_test/flutter_test.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/location/domain/location_permission_status.dart';
import 'package:montana_sos/features/location/domain/location_repository.dart';
import 'package:montana_sos/features/location/domain/position_data.dart';
import 'package:montana_sos/features/location/presentation/location_cubit.dart';
import 'package:montana_sos/features/location/presentation/location_state.dart';

void main() {
  test(
    'LocationCubit requests and saves a position immediately when granted',
    () async {
      final repository = _FakeLocationRepository(
        permissionStatus: LocationPermissionStatus.granted,
      );
      final cubit = LocationCubit(repository);

      await cubit.start();

      expect(cubit.state, isA<LocationGranted>());
      expect(repository.getCurrentCount, 1);
      expect(repository.saveCount, 1);
      expect(repository.lastKnown, _position);

      await cubit.close();
    },
  );

  test(
    'LocationCubit does not request or save a position when denied',
    () async {
      final repository = _FakeLocationRepository(
        permissionStatus: LocationPermissionStatus.denied,
      );
      final cubit = LocationCubit(repository);

      await cubit.start();

      expect(cubit.state, isA<LocationDenied>());
      expect(repository.getCurrentCount, 0);
      expect(repository.saveCount, 0);

      await cubit.close();
    },
  );
}

const _position = PositionData(lat: 46.8523, lng: -121.7603, altitude: 4392);

class _FakeLocationRepository implements LocationRepository {
  _FakeLocationRepository({required this.permissionStatus});

  final LocationPermissionStatus permissionStatus;
  PositionData? _lastKnown;
  int getCurrentCount = 0;
  int saveCount = 0;

  @override
  PositionData? get lastKnown => _lastKnown;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    return permissionStatus;
  }

  @override
  Future<Result<PositionData>> getCurrent() async {
    getCurrentCount++;
    _lastKnown = _position;
    return const Success(_position);
  }

  @override
  Future<Result<void>> save(PositionData position) async {
    saveCount++;
    return const Success<void>(null);
  }
}
