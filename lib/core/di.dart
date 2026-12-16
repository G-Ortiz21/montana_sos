import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/chat/data/chat_remote_data_source.dart';
import '../features/chat/data/chat_repository_impl.dart';
import '../features/chat/domain/chat_repository.dart';
import '../features/fall_detection/data/accelerometer_repository_impl.dart';
import '../features/fall_detection/data/fall_event_repository_impl.dart';
import '../features/fall_detection/data/real_accelerometer_source.dart';
import '../features/fall_detection/data/simulated_accelerometer_source.dart';
import '../features/fall_detection/domain/accelerometer_repository.dart';
import '../features/fall_detection/domain/fall_event_repository.dart';
import '../features/location/data/location_repository_impl.dart';
import '../features/location/domain/location_repository.dart';
import '../features/map/data/position_repository_impl.dart';
import '../features/map/domain/position_repository.dart';
import '../features/weather/data/weather_remote_data_source.dart';
import '../features/weather/data/weather_repository_impl.dart';
import '../features/weather/domain/weather_repository.dart';

final getIt = GetIt.instance;

void setupDi() {
  getIt.registerLazySingleton<SupabaseClient>(() => Supabase.instance.client);
  getIt.registerLazySingleton(
    () => Dio(
      BaseOptions(
        baseUrl: 'https://api.open-meteo.com/v1',
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ),
    ),
  );
  getIt.registerLazySingleton(
    () => ChatRemoteDataSource(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(getIt<ChatRemoteDataSource>()),
  );
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<PositionRepository>(
    () => PositionRepositoryImpl(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton<RealAccelerometerSource>(
    () => RealAccelerometerSource(),
  );
  getIt.registerLazySingleton<SimulatedAccelerometerSource>(
    () => SimulatedAccelerometerSource(),
    dispose: (source) => source.dispose(),
  );
  getIt.registerLazySingleton<AccelerometerRepositoryImpl>(
    () => AccelerometerRepositoryImpl(
      getIt<RealAccelerometerSource>(),
      getIt<SimulatedAccelerometerSource>(),
    ),
    dispose: (repository) => repository.dispose(),
  );
  getIt.registerLazySingleton<AccelerometerRepository>(
    () => getIt<AccelerometerRepositoryImpl>(),
  );
  getIt.registerLazySingleton<FallEventRepository>(
    () => FallEventRepositoryImpl(getIt<SupabaseClient>()),
  );
  getIt.registerLazySingleton(
    () => WeatherRemoteDataSource(getIt<Dio>()),
  );
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(getIt<WeatherRemoteDataSource>()),
  );
}
