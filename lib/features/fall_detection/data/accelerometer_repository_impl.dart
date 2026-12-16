import 'dart:async';

import '../domain/accelerometer_repository.dart';
import '../domain/sensor_mode.dart';
import 'real_accelerometer_source.dart';
import 'simulated_accelerometer_source.dart';

class AccelerometerRepositoryImpl implements AccelerometerRepository {
  AccelerometerRepositoryImpl(
    this._realSource,
    this._simulatedSource,
  ) {
    _switchSource();
  }

  final RealAccelerometerSource _realSource;
  final SimulatedAccelerometerSource _simulatedSource;
  final StreamController<double> _magnitudeController =
      StreamController<double>.broadcast();
  final StreamController<SensorMode> _modeController =
      StreamController<SensorMode>.broadcast();

  StreamSubscription<double>? _sourceSubscription;
  Future<void> _switchTask = Future<void>.value();
  SensorMode _mode = SensorMode.real;
  int _switchGeneration = 0;
  bool _isDisposed = false;

  @override
  Stream<double> get magnitude => _magnitudeController.stream;

  @override
  SensorMode get mode => _mode;

  @override
  Stream<SensorMode> get modeStream => _modeController.stream;

  @override
  void setMode(SensorMode mode) {
    if (_isDisposed || mode == _mode) return;
    _mode = mode;
    _modeController.add(mode);
    _switchSource();
  }

  @override
  void setSimulatedValue(double value) {
    _simulatedSource.setSimulatedValue(value);
  }

  @override
  void simulateFall() {
    _simulatedSource.simulateFall();
  }

  void _switchSource() {
    final previousSubscription = _sourceSubscription;
    _sourceSubscription = null;
    final generation = ++_switchGeneration;

    _switchTask = _switchTask.then((_) async {
      await previousSubscription?.cancel();
      if (_isDisposed || generation != _switchGeneration) return;

      final source = switch (_mode) {
        SensorMode.real => _realSource.magnitude,
        SensorMode.simulated => _simulatedSource.magnitude,
      };
      _sourceSubscription = source.listen(
        _magnitudeController.add,
        onError: (Object error, StackTrace stackTrace) {
          _magnitudeController.addError(error, stackTrace);
        },
      );
    });
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _switchGeneration++;
    await _switchTask;
    await _sourceSubscription?.cancel();
    await _magnitudeController.close();
    await _modeController.close();
  }
}
