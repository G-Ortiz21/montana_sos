import 'package:dio/dio.dart';

import 'weather_model.dart';

class WeatherRemoteDataSource {
  WeatherRemoteDataSource(this._dio);

  final Dio _dio;

  Future<WeatherModel> getAt(double lat, double lng) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/forecast',
      queryParameters: {
        'latitude': lat,
        'longitude': lng,
        'current': 'temperature_2m,wind_speed_10m',
      },
    );
    final current = response.data?['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('Respuesta de clima inválida.');
    }
    return WeatherModel.fromJson(current);
  }
}
