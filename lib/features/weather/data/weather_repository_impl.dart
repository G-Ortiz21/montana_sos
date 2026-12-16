import 'package:dio/dio.dart';

import '../../../core/result.dart';
import '../domain/weather.dart';
import '../domain/weather_repository.dart';
import 'weather_remote_data_source.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  WeatherRepositoryImpl(this._remoteDataSource);

  final WeatherRemoteDataSource _remoteDataSource;

  @override
  Future<Result<Weather>> getAt(double lat, double lng) async {
    try {
      final weather = await _remoteDataSource.getAt(lat, lng);
      return Success<Weather>(weather);
    } on DioException {
      return const Failure<Weather>('No se pudo obtener el clima');
    } on FormatException {
      return const Failure<Weather>('No se pudo obtener el clima');
    }
  }
}
