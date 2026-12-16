import 'dart:math' show sqrt;

import 'package:sensors_plus/sensors_plus.dart';

class RealAccelerometerSource {
  RealAccelerometerSource({Stream<AccelerometerEvent> Function()? eventStream})
    : _eventStream = eventStream ?? (() => accelerometerEventStream());

  final Stream<AccelerometerEvent> Function() _eventStream;

  Stream<double> get magnitude {
    return _eventStream().map(
      (event) => sqrt(
        event.x * event.x + event.y * event.y + event.z * event.z,
      ),
    );
  }
}
