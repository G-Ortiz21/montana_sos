import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/chat/domain/chat_message.dart';
import 'package:montana_sos/features/chat/domain/chat_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/accelerometer_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_event.dart';
import 'package:montana_sos/features/fall_detection/domain/fall_event_repository.dart';
import 'package:montana_sos/features/fall_detection/domain/sensor_mode.dart';
import 'package:montana_sos/features/location/domain/location_permission_status.dart';
import 'package:montana_sos/features/location/domain/location_repository.dart';
import 'package:montana_sos/features/location/domain/position_data.dart';
import 'package:montana_sos/features/map/domain/position_repository.dart';
import 'package:montana_sos/features/role_selection/domain/app_role.dart';
import 'package:montana_sos/features/role_selection/presentation/role_cubit.dart';
import 'package:montana_sos/features/weather/domain/weather.dart';
import 'package:montana_sos/features/weather/domain/weather_repository.dart';
import 'package:montana_sos/main.dart';

final _getIt = GetIt.instance;
late _FakeLocationRepository _locationRepository;
late _FakeAccelerometerRepository _accelerometerRepository;
late _FakeChatRepository _chatRepository;
late _FakeFallEventRepository _fallEventRepository;
late _FakePositionRepository _positionRepository;
late _FakeWeatherRepository _weatherRepository;

void main() {
  setUp(() {
    _locationRepository = _FakeLocationRepository();
    _accelerometerRepository = _FakeAccelerometerRepository();
    _chatRepository = _FakeChatRepository();
    _fallEventRepository = _FakeFallEventRepository();
    _positionRepository = _FakePositionRepository();
    _weatherRepository = _FakeWeatherRepository();
    _getIt.registerSingleton<ChatRepository>(_chatRepository);
    _getIt.registerSingleton<LocationRepository>(_locationRepository);
    _getIt.registerSingleton<AccelerometerRepository>(_accelerometerRepository);
    _getIt.registerSingleton<FallEventRepository>(_fallEventRepository);
    _getIt.registerSingleton<PositionRepository>(_positionRepository);
    _getIt.registerSingleton<WeatherRepository>(_weatherRepository);
  });

  tearDown(() async {
    await _getIt.reset();
    await _accelerometerRepository.dispose();
    await _fallEventRepository.dispose();
    await _positionRepository.dispose();
  });

  test('RoleCubit stores the selected role', () {
    final cubit = RoleCubit();
    expect(cubit.state, isNull);

    cubit.selectRole(AppRole.andinista);

    expect(cubit.state, AppRole.andinista);
    cubit.close();
  });

  testWidgets('Role pages open, show chat, and return to home', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();
    expect(find.text('Andinista'), findsNWidgets(2));
    expect(find.text('Mensaje del sistema'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Mensaje del sistema')).style?.fontStyle,
      FontStyle.italic,
    );
    expect(
      tester
          .widget<Align>(
            find
                .ancestor(
                  of: find.text('Mensaje propio'),
                  matching: find.byType(Align),
                )
                .first,
          )
          .alignment,
      Alignment.centerRight,
    );
    expect(
      tester
          .widget<Align>(
            find
                .ancestor(
                  of: find.text('Mensaje ajeno'),
                  matching: find.byType(Align),
                )
                .first,
          )
          .alignment,
      Alignment.centerLeft,
    );

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar como andinista'), findsOneWidget);

    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();
    expect(find.text('Rescatista'), findsNWidgets(2));

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });

  testWidgets('Denied location permission keeps the Andinista page open', (
    tester,
  ) async {
    _locationRepository.permissionStatus = LocationPermissionStatus.denied;
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'La ubicación es necesaria para que el rescatista pueda ver',
      ),
      findsOneWidget,
    );
    expect(find.text('Salir'), findsOneWidget);
    expect(find.text('Mensaje del sistema'), findsOneWidget);
  });

  testWidgets(
    'Location is saved immediately, periodically, and stops on exit',
    (tester) async {
      await tester.pumpWidget(const MyApp());

      await tester.tap(find.text('Entrar como andinista'));
      await tester.pumpAndSettle();
      expect(_locationRepository.getCurrentCount, 1);
      expect(_locationRepository.saveCount, 1);

      await tester.pump(const Duration(seconds: 15));
      await tester.pump();
      expect(_locationRepository.getCurrentCount, 2);
      expect(_locationRepository.saveCount, 2);

      await tester.tap(find.text('Salir'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 30));
      await tester.pump();
      expect(_locationRepository.getCurrentCount, 2);
      expect(_locationRepository.saveCount, 2);
    },
  );

  testWidgets('Simulator controls require simulated mode', (tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Sensor: Real'), findsOneWidget);
    await tester.tap(find.text('Sensor: Real'));
    await tester.pumpAndSettle();

    expect(find.text('Sensor real / Simulado'), findsOneWidget);
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNull);
    expect(_simulateFallButton(tester).onPressed, isNull);

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(_accelerometerRepository.mode, SensorMode.simulated);
    expect(tester.widget<Slider>(find.byType(Slider)).onChanged, isNotNull);
    expect(_simulateFallButton(tester).onPressed, isNotNull);

    tester.widget<Slider>(find.byType(Slider)).onChanged!.call(17.5);
    await tester.pump();
    expect(_accelerometerRepository.simulatedValue, 17.5);

    await tester.tap(find.text('Simular caída'));
    expect(_accelerometerRepository.simulatedFallCount, 1);
  });

  testWidgets('Andinista can confirm a detected fall', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sensor: Real'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simular caída'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Posible caída detectada'), findsOneWidget);
    expect(find.text('Estoy bien'), findsOneWidget);

    await tester.tap(find.text('Estoy bien'));
    await tester.pumpAndSettle();

    expect(find.text('Posible caída detectada'), findsNothing);
    expect(_fallEventRepository.events.single.status, 'confirmed_ok');
    expect(_fallEventRepository.events.single.lat, 46.8523);
    expect(_fallEventRepository.events.single.lng, -121.7603);
    expect(_chatRepository.systemMessages, [
      'El andinista indicó que está bien',
    ]);
  });

  testWidgets('Rescatista sees only incoming fall alerts', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();

    expect(find.text('Esperando posición del andinista'), findsNWidgets(2));

    _fallEventRepository.eventsController.add(
      FallEvent(
        id: 'fall-1',
        status: 'no_response',
        createdAt: DateTime(2026, 12, 16, 16, 23, 21),
        lat: 46.8523,
        lng: -121.7603,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Posible caída del andinista'), findsOneWidget);
    expect(find.text('Hora: 16:23:21'), findsOneWidget);
    expect(find.text('Lat: 46.85230, Lng: -121.76030'), findsOneWidget);
  });
}

FilledButton _simulateFallButton(WidgetTester tester) {
  final finder = find.ancestor(
    of: find.text('Simular caída'),
    matching: find.byType(FilledButton),
  );
  return tester.widget<FilledButton>(finder);
}

class _FakeChatRepository implements ChatRepository {
  final systemMessages = <String>[];

  @override
  Stream<List<ChatMessage>> watchMessages() {
    final now = DateTime.utc(2026);
    return Stream.value([
      ChatMessage(
        id: '1',
        senderRole: 'andinista',
        content: 'Mensaje propio',
        isSystem: false,
        createdAt: now,
      ),
      ChatMessage(
        id: '2',
        senderRole: 'rescatista',
        content: 'Mensaje ajeno',
        isSystem: false,
        createdAt: now,
      ),
      ChatMessage(
        id: '3',
        senderRole: 'sistema',
        content: 'Mensaje del sistema',
        isSystem: true,
        createdAt: now,
      ),
    ]);
  }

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
  final events = <_SavedFallEvent>[];
  final eventsController = StreamController<FallEvent>.broadcast();

  @override
  Stream<FallEvent> watchNewEvents() => eventsController.stream;

  @override
  Future<Result<void>> save({
    double? lat,
    double? lng,
    required String status,
  }) async {
    events.add(_SavedFallEvent(lat: lat, lng: lng, status: status));
    return const Success<void>(null);
  }

  Future<void> dispose() => eventsController.close();
}

class _FakePositionRepository implements PositionRepository {
  final controller = StreamController<PositionData?>.broadcast();

  @override
  Stream<PositionData?> watchLast() => controller.stream;

  Future<void> dispose() => controller.close();
}

class _FakeWeatherRepository implements WeatherRepository {
  @override
  Future<Result<Weather>> getAt(double lat, double lng) async {
    return const Success(Weather(temperatureC: 12.5, windSpeedKmh: 8.3));
  }
}

class _SavedFallEvent {
  const _SavedFallEvent({this.lat, this.lng, required this.status});

  final double? lat;
  final double? lng;
  final String status;
}

class _FakeLocationRepository implements LocationRepository {
  LocationPermissionStatus permissionStatus = LocationPermissionStatus.granted;
  PositionData? _lastKnown;
  int getCurrentCount = 0;
  int saveCount = 0;

  static const _position = PositionData(
    lat: 46.8523,
    lng: -121.7603,
    altitude: 4392,
  );

  @override
  PositionData? get lastKnown => _lastKnown;

  @override
  Future<LocationPermissionStatus> requestPermission() async {
    return permissionStatus;
  }

  @override
  Future<Result<PositionData>> getCurrent() async {
    getCurrentCount++;
    _lastKnown = _position;
    return const Success(_position);
  }

  @override
  Future<Result<void>> save(PositionData position) async {
    saveCount++;
    return const Success<void>(null);
  }
}

class _FakeAccelerometerRepository implements AccelerometerRepository {
  final _magnitudeController = StreamController<double>.broadcast();
  final _modeController = StreamController<SensorMode>.broadcast();
  SensorMode _mode = SensorMode.real;
  double? simulatedValue;
  int simulatedFallCount = 0;

  @override
  Stream<double> get magnitude => _magnitudeController.stream;

  @override
  SensorMode get mode => _mode;

  @override
  Stream<SensorMode> get modeStream => _modeController.stream;

  @override
  void setMode(SensorMode mode) {
    _mode = mode;
    _modeController.add(mode);
  }

  @override
  void setSimulatedValue(double value) {
    simulatedValue = value;
  }

  @override
  void simulateFall() {
    simulatedFallCount++;
    _magnitudeController
      ..add(1)
      ..add(30);
  }

  Future<void> dispose() async {
    await _magnitudeController.close();
    await _modeController.close();
  }
}
