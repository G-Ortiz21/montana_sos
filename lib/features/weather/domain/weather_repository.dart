import '../../../core/result.dart';
import 'weather.dart';

abstract interface class WeatherRepository {
  Future<Result<Weather>> getAt(double lat, double lng);
}
