import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/location/domain/position_data.dart';
import 'package:montana_sos/features/map/domain/position_repository.dart';
import 'package:montana_sos/features/map/presentation/map_cubit.dart';
import 'package:montana_sos/features/weather/domain/weather.dart';
import 'package:montana_sos/features/weather/domain/weather_repository.dart';
import 'package:montana_sos/features/weather/presentation/weather_card.dart';
import 'package:montana_sos/features/weather/presentation/weather_cubit.dart';

void main() {
  testWidgets(
    'WeatherCard waits for position, loads once, and can retry or update',
    (tester) async {
      final positionRepository = _FakePositionRepository();
      final weatherRepository = _FakeWeatherRepository();
      await tester.pumpWidget(
        MaterialApp(
          home: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => MapCubit(positionRepository)),
              BlocProvider(create: (_) => WeatherCubit(weatherRepository)),
            ],
            child: const Scaffold(body: WeatherCard()),
          ),
        ),
      );

      expect(find.text('Esperando posición del andinista'), findsOneWidget);
      expect(weatherRepository.calls, isEmpty);

      const firstPosition = PositionData(
        lat: 46.8,
        lng: -121.7,
        altitude: 100,
      );
      positionRepository.controller.add(firstPosition);
      await tester.pumpAndSettle();

      expect(weatherRepository.calls, [
        [46.8, -121.7],
      ]);
      expect(find.text('No se pudo obtener el clima'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      weatherRepository.failureMessage = null;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Temperatura: 12.5 °C'), findsOneWidget);
      expect(find.text('Viento: 8.3 km/h'), findsOneWidget);

      const updatedPosition = PositionData(
        lat: 46.9,
        lng: -121.8,
        altitude: 110,
      );
      positionRepository.controller.add(updatedPosition);
      await tester.pumpAndSettle();
      expect(weatherRepository.calls, hasLength(2));

      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();
      expect(weatherRepository.calls, [
        [46.8, -121.7],
        [46.8, -121.7],
        [46.9, -121.8],
      ]);

      await tester.pumpWidget(const SizedBox.shrink());
      await positionRepository.controller.close();
    },
  );
}

class _FakePositionRepository implements PositionRepository {
  final controller = StreamController<PositionData?>.broadcast();

  @override
  Stream<PositionData?> watchLast() => controller.stream;
}

class _FakeWeatherRepository implements WeatherRepository {
  String? failureMessage = 'No se pudo obtener el clima';
  final calls = <List<double>>[];

  @override
  Future<Result<Weather>> getAt(double lat, double lng) async {
    calls.add([lat, lng]);
    final message = failureMessage;
    if (message != null) return Failure(message);
    return const Success(Weather(temperatureC: 12.5, windSpeedKmh: 8.3));
  }
}
