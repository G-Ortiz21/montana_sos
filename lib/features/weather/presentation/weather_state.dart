import 'package:equatable/equatable.dart';

import '../domain/weather.dart';

sealed class WeatherState extends Equatable {
  const WeatherState();
}

final class WeatherLoading extends WeatherState {
  const WeatherLoading();

  @override
  List<Object?> get props => [];
}

final class WeatherLoaded extends WeatherState {
  const WeatherLoaded(this.weather);

  final Weather weather;

  @override
  List<Object?> get props => [weather];
}

final class WeatherError extends WeatherState {
  const WeatherError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
