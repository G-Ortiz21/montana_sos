import 'package:get_it/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/chat/data/chat_remote_data_source.dart';
import '../features/chat/data/chat_repository_impl.dart';
import '../features/chat/domain/chat_repository.dart';
import '../features/location/data/location_repository_impl.dart';
import '../features/location/domain/location_repository.dart';

final getIt = GetIt.instance;

void setupDi() {
  getIt.registerLazySingleton<SupabaseClient>(
    () => Supabase.instance.client,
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
}
