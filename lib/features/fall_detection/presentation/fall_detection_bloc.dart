import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../chat/domain/chat_repository.dart';
import '../../location/domain/location_repository.dart';
import '../domain/accelerometer_repository.dart';
import '../domain/fall_detection_event.dart';
import '../domain/fall_detection_state.dart';
import '../domain/fall_event_repository.dart';
import '../domain/sensor_mode.dart';

const double _freeFallThreshold = 2.0;
const double _impactThreshold = 25.0;
const Duration _fallDetectionWindow = Duration(milliseconds: 500);
const int _countdownDurationSeconds = 20;
const Duration _countdownTickInterval = Duration(seconds: 1);

class FallDetectionBloc
    extends Bloc<FallDetectionEvent, FallDetectionState> {
  factory FallDetectionBloc({
    required AccelerometerRepository accelerometerRepository,
    required LocationRepository locationRepository,
    required ChatRepository chatRepository,
    required FallEventRepository fallEventRepository,
  }) {
    return FallDetectionBloc._(
      accelerometerRepository,
      locationRepository,
      chatRepository,
      fallEventRepository,
    );
  }

  FallDetectionBloc._(
    this._accelerometerRepository,
    this._locationRepository,
    this._chatRepository,
    this._fallEventRepository,
  ) : _mode = _accelerometerRepository.mode,
       super(Monitoring(0, _accelerometerRepository.mode)) {
    on<ReadingReceived>(_onReadingReceived);
    on<ImOkPressed>(_onImOkPressed);
    on<CountdownTicked>(_onCountdownTicked);
    on<CountdownFinished>(_onCountdownFinished);
    on<_SensorModeChanged>(_onSensorModeChanged);

    _magnitudeSubscription = _accelerometerRepository.magnitude.listen(
      (reading) {
        if (!isClosed) add(ReadingReceived(reading));
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
      },
    );
    _modeSubscription = _accelerometerRepository.modeStream.listen(
      (mode) {
        if (!isClosed) add(_SensorModeChanged(mode));
      },
      onError: (Object error, StackTrace stackTrace) {
        addError(error, stackTrace);
      },
    );
  }

  final AccelerometerRepository _accelerometerRepository;
  final LocationRepository _locationRepository;
  final ChatRepository _chatRepository;
  final FallEventRepository _fallEventRepository;

  late final StreamSubscription<double> _magnitudeSubscription;
  late final StreamSubscription<SensorMode> _modeSubscription;
  Timer? _countdownTimer;
  DateTime? _lastLowReadingAt;
  SensorMode _mode;
  bool _isResolvingCountdown = false;

  void _onReadingReceived(
    ReadingReceived event,
    Emitter<FallDetectionState> emit,
  ) {
    final currentState = state;
    if (currentState is CountingDown) {
      emit(CountingDown(currentState.secondsLeft, event.value, _mode));
      return;
    }

    final now = DateTime.now();
    final lowReadingAt = _lastLowReadingAt;
    final fallDetected =
        event.value > _impactThreshold &&
        lowReadingAt != null &&
        now.difference(lowReadingAt) <= _fallDetectionWindow;

    if (event.value < _freeFallThreshold) {
      _lastLowReadingAt = now;
    } else if (lowReadingAt != null &&
        now.difference(lowReadingAt) > _fallDetectionWindow) {
      _lastLowReadingAt = null;
    }

    emit(Monitoring(event.value, _mode));
    if (fallDetected) {
      _lastLowReadingAt = null;
      _startCountdown(event.value, emit);
    }
  }

  void _startCountdown(
    double reading,
    Emitter<FallDetectionState> emit,
  ) {
    _countdownTimer?.cancel();
    emit(CountingDown(_countdownDurationSeconds, reading, _mode));
    _countdownTimer = Timer.periodic(
      _countdownTickInterval,
      (_) => add(const CountdownTicked()),
    );
  }

  void _onCountdownTicked(
    CountdownTicked event,
    Emitter<FallDetectionState> emit,
  ) {
    final currentState = state;
    if (currentState is! CountingDown || _isResolvingCountdown) return;
    if (currentState.secondsLeft == 0) return;

    if (currentState.secondsLeft <= 1) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      emit(CountingDown(0, currentState.reading, _mode));
      add(const CountdownFinished());
      return;
    }

    emit(
      CountingDown(currentState.secondsLeft - 1, currentState.reading, _mode),
    );
  }

  Future<void> _onImOkPressed(
    ImOkPressed event,
    Emitter<FallDetectionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CountingDown || _isResolvingCountdown) return;

    _isResolvingCountdown = true;
    _cancelCountdownTimer();
    _lastLowReadingAt = null;

    try {
      await _saveFallEvent('confirmed_ok');
      await _sendSystemMessage('El andinista indicó que está bien');
    } finally {
      _isResolvingCountdown = false;
      if (!emit.isDone) {
        emit(Monitoring(_currentReading, _mode));
      }
    }
  }

  Future<void> _onCountdownFinished(
    CountdownFinished event,
    Emitter<FallDetectionState> emit,
  ) async {
    final currentState = state;
    if (currentState is! CountingDown || _isResolvingCountdown) return;

    _isResolvingCountdown = true;
    _cancelCountdownTimer();
    _lastLowReadingAt = null;

    try {
      await _saveFallEvent('no_response');
      await _sendSystemMessage(
        'ALERTA: posible caída del andinista sin respuesta',
      );
    } finally {
      _isResolvingCountdown = false;
      if (!emit.isDone) {
        emit(Monitoring(_currentReading, _mode));
      }
    }
  }

  Future<void> _saveFallEvent(String status) async {
    try {
      final position = _locationRepository.lastKnown;
      _reportResult(
        await _fallEventRepository.save(
          lat: position?.lat,
          lng: position?.lng,
          status: status,
        ),
      );
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  Future<void> _sendSystemMessage(String message) async {
    try {
      _reportResult(await _chatRepository.sendSystem(message));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
    }
  }

  void _reportResult(Result<void> result) {
    if (result case Failure<void>(:final message)) {
      addError(StateError(message), StackTrace.current);
    }
  }

  void _onSensorModeChanged(
    _SensorModeChanged event,
    Emitter<FallDetectionState> emit,
  ) {
    _mode = event.mode;
    _lastLowReadingAt = null;
    emit(
      switch (state) {
        Monitoring(:final reading) => Monitoring(reading, _mode),
        CountingDown(:final secondsLeft, :final reading) =>
          CountingDown(secondsLeft, reading, _mode),
      },
    );
  }

  void _cancelCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  double get _currentReading {
    return switch (state) {
      Monitoring(:final reading) => reading,
      CountingDown(:final reading) => reading,
    };
  }

  @override
  Future<void> close() async {
    _cancelCountdownTimer();
    await _magnitudeSubscription.cancel();
    await _modeSubscription.cancel();
    await super.close();
  }
}

final class _SensorModeChanged extends FallDetectionEvent {
  const _SensorModeChanged(this.mode);

  final SensorMode mode;

  @override
  List<Object?> get props => [mode];
}
