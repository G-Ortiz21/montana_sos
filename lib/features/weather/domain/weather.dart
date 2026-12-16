import 'package:equatable/equatable.dart';

class Weather extends Equatable {
  const Weather({
    required this.temperatureC,
    required this.windSpeedKmh,
  });

  final double temperatureC;
  final double windSpeedKmh;

  @override
  List<Object?> get props => [temperatureC, windSpeedKmh];
}
