import 'dart:async';

class SimulatedAccelerometerSource {
  static const _sampleInterval = Duration(milliseconds: 100);
  static const _fallDuration = Duration(milliseconds: 300);
  static const _impactDuration = Duration(milliseconds: 100);
  static const _fallValue = 0.2;
  static const _impactValue = 35.0;
  static const _defaultValue = 9.8;

  final StreamController<double> _controller =
      StreamController<double>.broadcast();

  Timer? _sampleTimer;
  Timer? _fallTimer;
  double _simulatedValue = _defaultValue;
  double _currentValue = _defaultValue;
  bool _isSimulatingFall = false;
  bool _isDisposed = false;

  SimulatedAccelerometerSource() {
    _sampleTimer = Timer.periodic(
      _sampleInterval,
      (_) => _controller.add(_currentValue),
    );
  }

  Stream<double> get magnitude => _controller.stream;

  void setSimulatedValue(double value) {
    if (_isDisposed) return;
    _simulatedValue = value;
    if (!_isSimulatingFall) {
      _currentValue = value;
    }
  }

  void simulateFall() {
    if (_isDisposed) return;
    _fallTimer?.cancel();
    _isSimulatingFall = true;
    _currentValue = _fallValue;
    _controller.add(_currentValue);
    _fallTimer = Timer(_fallDuration, () {
      if (_isDisposed) return;
      _currentValue = _impactValue;
      _controller.add(_currentValue);
      _fallTimer = Timer(_impactDuration, () {
        if (_isDisposed) return;
        _currentValue = _simulatedValue;
        _isSimulatingFall = false;
        _controller.add(_currentValue);
        _fallTimer = null;
      });
    });
  }

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _sampleTimer?.cancel();
    _fallTimer?.cancel();
    await _controller.close();
  }
}
