import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/fall_detection/domain/accelerometer_repository.dart';
import '../features/fall_detection/domain/sensor_mode.dart';

class SensorModeCubit extends Cubit<SensorMode> {
  SensorModeCubit(this._repository) : super(_repository.mode);

  final AccelerometerRepository _repository;

  void setMode(SensorMode mode) {
    if (mode == state) return;
    _repository.setMode(mode);
    emit(mode);
  }

  void setSimulatedValue(double value) {
    _repository.setSimulatedValue(value);
  }

  void simulateFall() {
    _repository.simulateFall();
  }
}
