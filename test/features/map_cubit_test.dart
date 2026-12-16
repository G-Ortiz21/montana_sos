import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:montana_sos/features/location/domain/position_data.dart';
import 'package:montana_sos/features/map/domain/position_repository.dart';
import 'package:montana_sos/features/map/presentation/map_cubit.dart';
import 'package:montana_sos/features/map/presentation/map_state.dart';

void main() {
  test('MapCubit emits each latest position from the repository', () async {
    final repository = _FakePositionRepository();
    final cubit = MapCubit(repository);
    const first = PositionData(lat: 46.8, lng: -121.7, altitude: 100);
    const second = PositionData(lat: 46.9, lng: -121.8, altitude: 110);

    final firstState = cubit.stream.firstWhere(
      (state) => state.position == first,
    );
    repository.controller.add(first);
    expect(await firstState, const MapState(position: first));

    final secondState = cubit.stream.firstWhere(
      (state) => state.position == second,
    );
    repository.controller.add(second);
    expect(await secondState, const MapState(position: second));

    await cubit.close();
    await repository.controller.close();
  });
}

class _FakePositionRepository implements PositionRepository {
  final controller = StreamController<PositionData?>.broadcast();

  @override
  Stream<PositionData?> watchLast() => controller.stream;
}
