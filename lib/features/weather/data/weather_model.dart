import '../domain/weather.dart';

class WeatherModel extends Weather {
  const WeatherModel({
    required super.temperatureC,
    required super.windSpeedKmh,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final temperature = json['temperature_2m'];
    final windSpeed = json['wind_speed_10m'];
    if (temperature is! num || windSpeed is! num) {
      throw const FormatException('Respuesta de clima inválida.');
    }

    return WeatherModel(
      temperatureC: temperature.toDouble(),
      windSpeedKmh: windSpeed.toDouble(),
    );
  }
}
