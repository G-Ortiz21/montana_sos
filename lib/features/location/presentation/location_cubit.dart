import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../domain/location_permission_status.dart';
import '../domain/location_repository.dart';
import 'location_state.dart';

class LocationCubit extends Cubit<LocationState> {
  LocationCubit(this._repository) : super(const LocationInitial());

  static const _updateInterval = Duration(seconds: 15);

  final LocationRepository _repository;
  Timer? _timer;
  bool _started = false;
  bool _isUpdating = false;

  Future<void> start() async {
    if (_started || isClosed) return;
    _started = true;

    try {
      final permission = await _repository.requestPermission();
      if (isClosed) return;

      if (permission == LocationPermissionStatus.denied) {
        emit(const LocationDenied());
        return;
      }

      emit(const LocationGranted());
      await _updateAndSave();
      if (!isClosed) {
        _timer = Timer.periodic(_updateInterval, (_) {
          unawaited(_updateAndSave());
        });
      }
    } on Exception catch (error) {
      if (!isClosed) {
        emit(LocationDenied(errorMessage: error.toString()));
      }
    }
  }

  Future<void> _updateAndSave() async {
    if (_isUpdating || isClosed) return;
    _isUpdating = true;

    try {
      final result = await _repository.getCurrent();
      if (isClosed) return;

      switch (result) {
        case Success(:final data):
          final saveResult = await _repository.save(data);
          if (isClosed) return;
          switch (saveResult) {
            case Success<void>():
              emit(const LocationGranted());
            case Failure<void>(:final message):
              emit(LocationGranted(errorMessage: message));
          }
        case Failure(:final message):
          emit(LocationGranted(errorMessage: message));
      }
    } on Exception catch (error) {
      if (!isClosed) {
        emit(LocationGranted(errorMessage: error.toString()));
      }
    } finally {
      _isUpdating = false;
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
