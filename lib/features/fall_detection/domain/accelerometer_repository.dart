import 'sensor_mode.dart';

abstract interface class AccelerometerRepository {
  Stream<double> get magnitude;

  SensorMode get mode;

  Stream<SensorMode> get modeStream;

  void setMode(SensorMode mode);

  void setSimulatedValue(double value);

  void simulateFall();
}
