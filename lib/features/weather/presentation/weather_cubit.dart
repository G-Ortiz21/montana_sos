import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result.dart';
import '../../location/domain/position_data.dart';
import '../domain/weather.dart';
import '../domain/weather_repository.dart';
import 'weather_state.dart';

class WeatherCubit extends Cubit<WeatherState> {
  WeatherCubit(this._repository) : super(const WeatherLoading());

  final WeatherRepository _repository;
  bool _isLoading = false;

  Future<void> load(PositionData position) async {
    if (_isLoading || isClosed) return;
    _isLoading = true;
    emit(const WeatherLoading());

    try {
      final result = await _repository.getAt(position.lat, position.lng);
      if (isClosed) return;

      switch (result) {
        case Success<Weather>(:final data):
          emit(WeatherLoaded(data));
        case Failure<Weather>(:final message):
          emit(WeatherError(message));
      }
    } on Exception catch (error, stackTrace) {
      addError(error, stackTrace);
      if (!isClosed) {
        emit(const WeatherError('No se pudo obtener el clima'));
      }
    } finally {
      _isLoading = false;
    }
  }
}
