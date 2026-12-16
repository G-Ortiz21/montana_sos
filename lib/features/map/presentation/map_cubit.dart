import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../location/domain/position_data.dart';
import '../domain/position_repository.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit(this._repository) : super(const MapState()) {
    _subscription = _repository.watchLast().listen(
      (position) => emit(MapState(position: position)),
      onError: (Object error, StackTrace stackTrace) {
        emit(MapState(position: state.position, errorMessage: error.toString()));
      },
    );
  }

  final PositionRepository _repository;
  late final StreamSubscription<PositionData?> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
