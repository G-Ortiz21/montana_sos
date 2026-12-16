import 'package:equatable/equatable.dart';

import 'sensor_mode.dart';

sealed class FallDetectionState extends Equatable {
  const FallDetectionState();
}

final class Monitoring extends FallDetectionState {
  const Monitoring(this.reading, this.mode);

  final double reading;
  final SensorMode mode;

  @override
  List<Object?> get props => [reading, mode];
}

final class CountingDown extends FallDetectionState {
  const CountingDown(this.secondsLeft, this.reading, this.mode);

  final int secondsLeft;
  final double reading;
  final SensorMode mode;

  @override
  List<Object?> get props => [secondsLeft, reading, mode];
}
