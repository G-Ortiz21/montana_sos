import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/chat/domain/chat_message.dart';
import 'package:montana_sos/features/chat/domain/chat_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/accelerometer_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_detection_event.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_detection_state.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_event.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_event_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/sensor_mode.dart';
import 'package:montana_sos/features/fall_detection/presentation/fall_detection_bloc.dart';
import 'package:montana_sos/features/location/domain/location_permission_status.dart';
import 'package:montana_sos/features/location/domain/location_repository.dart';
import 'package:montana_sos/features/location/domain/position_data.dart';
import 'package:montana_sos/features/role_selection/domain/app_role.dart';

void main() {
  test('Bloc detects low-to-impact readings and confirms the event', () async {
    final dependencies = _Dependencies();
    final bloc = dependencies.createBloc();

    final countdownFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown,
    );
    dependencies.accelerometer.addReading(1.0);
    dependencies.accelerometer.addReading(30.0);
    final countdown = await countdownFuture.timeout(const Duration(seconds: 1));

    final countdownState = countdown as CountingDown;
    expect(countdownState.secondsLeft, 20);
    expect(countdownState.reading, 30);

    final modeUpdateFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown && state.mode == SensorMode.simulated,
    );
    dependencies.accelerometer.setMode(SensorMode.simulated);
    await modeUpdateFuture.timeout(const Duration(seconds: 1));

    final lowUpdateFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown && state.reading == 1,
    );
    dependencies.accelerometer.addReading(1);
    await lowUpdateFuture.timeout(const Duration(seconds: 1));
    final impactUpdateFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown && state.reading == 30,
    );
    dependencies.accelerometer.addReading(30);
    await impactUpdateFuture.timeout(const Duration(seconds: 1));

    final monitoringFuture = bloc.stream.firstWhere(
      (state) => state is Monitoring && state.mode == SensorMode.simulated,
    );
    bloc.add(const ImOkPressed());
    final monitoring = await monitoringFuture.timeout(
      const Duration(seconds: 1),
    );

    expect(monitoring, isA<Monitoring>());
    expect(dependencies.fallEvents.saved.single.status, 'confirmed_ok');
    expect(dependencies.fallEvents.saved.single.lat, 46.8);
    expect(dependencies.fallEvents.saved.single.lng, -121.7);
    expect(dependencies.chat.systemMessages, [
      'El andinista indicó que está bien',
    ]);

    final stateAfterConfirmation = bloc.state;
    bloc.add(const CountdownTicked());
    await Future<void>.delayed(Duration.zero);
    expect(bloc.state, stateAfterConfirmation);

    await bloc.close();
    await dependencies.dispose();
  });

  test('Countdown expiry saves no_response and sends an alert', () async {
    final dependencies = _Dependencies();
    final bloc = dependencies.createBloc();
    final countdownFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown,
    );
    dependencies.accelerometer
      ..addReading(1)
      ..addReading(30);
    await countdownFuture.timeout(const Duration(seconds: 1));

    final monitoringFuture = bloc.stream.firstWhere(
      (state) => state is Monitoring,
    );
    for (var tick = 0; tick < 20; tick++) {
      bloc.add(const CountdownTicked());
    }
    await monitoringFuture.timeout(const Duration(seconds: 1));

    expect(dependencies.fallEvents.saved.single.status, 'no_response');
    expect(dependencies.fallEvents.saved.single.lat, 46.8);
    expect(dependencies.fallEvents.saved.single.lng, -121.7);
    expect(dependencies.chat.systemMessages, [
      'ALERTA: posible caída del andinista sin respuesta',
    ]);
    expect(bloc.state, isA<Monitoring>());

    await bloc.close();
    await dependencies.dispose();
  });

  test('Countdown timer ticks once per second', () async {
    final dependencies = _Dependencies();
    final bloc = dependencies.createBloc();
    final countdownFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown,
    );
    dependencies.accelerometer
      ..addReading(1)
      ..addReading(30);
    await countdownFuture.timeout(const Duration(seconds: 1));

    final tickFuture = bloc.stream.firstWhere(
      (state) => state is CountingDown && state.secondsLeft == 19,
    );
    final ticked = await tickFuture.timeout(const Duration(seconds: 2));
    expect((ticked as CountingDown).secondsLeft, 19);

    await bloc.close();
    await dependencies.dispose();
  });

  test('Impact must arrive within the fall detection window', () async {
    final dependencies = _Dependencies();
    final bloc = dependencies.createBloc();

    final monitoringFuture = bloc.stream.firstWhere(
      (state) => state is Monitoring && state.reading == 30,
    );
    bloc.add(const ReadingReceived(1));
    await Future<void>.delayed(const Duration(milliseconds: 550));
    bloc.add(const ReadingReceived(30));
    await monitoringFuture.timeout(const Duration(seconds: 1));

    expect(bloc.state, isA<Monitoring>());
    expect(dependencies.fallEvents.saved, isEmpty);
    expect(dependencies.chat.systemMessages, isEmpty);

    await bloc.close();
    await dependencies.dispose();
  });
}

class _Dependencies {
  final accelerometer = _FakeAccelerometerRepository();
  final location = _FakeLocationRepository();
  final chat = _FakeChatRepository();
  final fallEvents = _FakeFallEventRepository();

  FallDetectionBloc createBloc() {
    return FallDetectionBloc(
      accelerometerRepository: accelerometer,
      locationRepository: location,
      chatRepository: chat,
      fallEventRepository: fallEvents,
    );
  }

  Future<void> dispose() async {
    await accelerometer.dispose();
  }
}

class _FakeAccelerometerRepository implements AccelerometerRepository {
  final _magnitudeController = StreamController<double>.broadcast();
  final _modeController = StreamController<SensorMode>.broadcast();
  SensorMode _mode = SensorMode.real;

  @override
  Stream<double> get magnitude => _magnitudeController.stream;

  @override
  SensorMode get mode => _mode;

  @override
  Stream<SensorMode> get modeStream => _modeController.stream;

  void addReading(double reading) => _magnitudeController.add(reading);

  @override
  void setMode(SensorMode mode) {
    _mode = mode;
    _modeController.add(mode);
  }

  @override
  void setSimulatedValue(double value) {}

  @override
  void simulateFall() {}

  Future<void> dispose() async {
    await _magnitudeController.close();
    await _modeController.close();
  }
}

class _FakeLocationRepository implements LocationRepository {
  @override
  PositionData? get lastKnown =>
      const PositionData(lat: 46.8, lng: -121.7, altitude: 100);

  @override
  Future<LocationPermissionStatus> requestPermission() async =>
      LocationPermissionStatus.granted;

  @override
  Future<Result<PositionData>> getCurrent() async {
    return const Success(PositionData(lat: 0, lng: 0, altitude: 0));
  }

  @override
  Future<Result<void>> save(PositionData position) async {
    return const Success<void>(null);
  }
}

class _FakeChatRepository implements ChatRepository {
  final systemMessages = <String>[];

  @override
  Stream<List<ChatMessage>> watchMessages() => const Stream.empty();

  @override
  Future<Result<void>> send(AppRole role, String content) async {
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> sendSystem(String content) async {
    systemMessages.add(content);
    return const Success<void>(null);
  }
}

class _FakeFallEventRepository implements FallEventRepository {
  final saved = <_SavedEvent>[];

  @override
  Stream<FallEvent> watchNewEvents() => const Stream.empty();

  @override
  Future<Result<void>> save({
    double? lat,
    double? lng,
    required String status,
  }) async {
    saved.add(_SavedEvent(lat: lat, lng: lng, status: status));
    return const Success<void>(null);
  }
}

class _SavedEvent {
  const _SavedEvent({this.lat, this.lng, required this.status});

  final double? lat;
  final double? lng;
  final String status;
}
