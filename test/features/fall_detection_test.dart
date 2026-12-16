import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:montana_sos/features/fall_detection/data/accelerometer_repository_impl.dart';
import 'package:montana_sos/features/fall_detection/data/real_accelerometer_source.dart';
import 'package:montana_sos/features/fall_detection/data/simulated_accelerometer_source.dart';
import 'package:montana_sos/features/fall_detection/domain/sensor_mode.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  test(
    'RealAccelerometerSource emits acceleration magnitude including gravity',
    () async {
      final events = StreamController<AccelerometerEvent>.broadcast();
      final source = RealAccelerometerSource(eventStream: () => events.stream);
      final reading = source.magnitude.first;

      events.add(AccelerometerEvent(3, 4, 12, DateTime.now()));

      expect(await reading, 13);
      await events.close();
    },
  );

  test(
    'SimulatedAccelerometerSource emits a fall and returns to slider value',
    () async {
      final source = SimulatedAccelerometerSource();
      final values = <double>[];
      final completion = Completer<void>();
      final initialValue = Completer<double>();
      final subscription = source.magnitude.listen((value) {
        values.add(value);
        if (!initialValue.isCompleted) {
          initialValue.complete(value);
        }
        if (values.contains(35) && value == 8.5 && !completion.isCompleted) {
          completion.complete();
        }
      });

      expect(
        await initialValue.future.timeout(const Duration(seconds: 1)),
        9.8,
      );
      source.setSimulatedValue(8.5);
      source.simulateFall();
      await completion.future.timeout(const Duration(seconds: 2));

      expect(values, contains(9.8));
      expect(values.any((value) => value < 1), isTrue);
      expect(values, contains(35));
      expect(values.last, 8.5);

      await subscription.cancel();
      await source.dispose();
    },
  );

  test(
    'AccelerometerRepository switches sources without closing magnitude',
    () async {
      final events = StreamController<AccelerometerEvent>.broadcast();
      final realSource = RealAccelerometerSource(
        eventStream: () => events.stream,
      );
      final simulatedSource = SimulatedAccelerometerSource();
      final repository = AccelerometerRepositoryImpl(
        realSource,
        simulatedSource,
      );
      final readings = <double>[];
      final modes = <SensorMode>[];
      final magnitudeSubscription = repository.magnitude.listen(readings.add);
      final modeSubscription = repository.modeStream.listen(modes.add);

      await Future<void>.delayed(Duration.zero);
      events.add(AccelerometerEvent(0, 0, 9.8, DateTime.now()));
      await Future<void>.delayed(Duration.zero);
      expect(readings.last, 9.8);

      repository.setSimulatedValue(7.25);
      repository.setMode(SensorMode.simulated);
      await Future<void>.delayed(Duration.zero);
      expect(repository.mode, SensorMode.simulated);
      expect(modes, [SensorMode.simulated]);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(readings.last, 7.25);

      repository.setMode(SensorMode.real);
      await Future<void>.delayed(Duration.zero);
      events.add(AccelerometerEvent(0, 0, 12, DateTime.now()));
      await Future<void>.delayed(Duration.zero);
      expect(readings.last, 12);

      await magnitudeSubscription.cancel();
      await modeSubscription.cancel();
      await repository.dispose();
      await simulatedSource.dispose();
      await events.close();
    },
  );
}
