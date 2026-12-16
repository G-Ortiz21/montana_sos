# Reglas del proyecto (montana_sos)

## General
- Flutter (Dart 3). Todos los textos de interfaz en español.
- App de dos roles: andinista y rescatista. Roles como enum, sin autenticación.

## Arquitectura
- Clean Architecture + Vertical Slicing: lib/features/<feature>/{data,domain,presentation}, más lib/core y lib/shared.
- Dependencias: presentation -> domain <- data.
- La UI (presentation) NUNCA importa supabase_flutter, sensors_plus, geolocator ni dio. Solo habla con Bloc/Cubit.
- Los repositorios abstractos viven en domain; sus implementaciones en data.
- Los repositorios devuelven Result<T> (Success/Failure). Nunca lanzan excepciones a la UI.
- Inyección de dependencias con get_it en lib/core/di.dart.

## Estado (flutter_bloc + equatable)
- Bloc SOLO para fall_detection (máquina de estados con varios eventos).
- Todo lo demás usa Cubit.
- Estados inmutables con Equatable.

## Servicios
- Supabase sin Auth, clave anon. Tablas: messages, positions, fall_events.
- Mapa: flutter_map + OpenStreetMap, con userAgentPackageName.
- Clima: Open-Meteo con dio (timeouts de 8 s), sin API key.
- Acelerómetro con gravedad: sensors_plus accelerometerEventStream().

## Simulador del sensor
- La pantalla del andinista NO cambia según la fuente sea real o simulada.
- El interruptor, el slider y el botón Simular caída viven en un panel fuera de las pantallas de rol.
- La pantalla solo muestra la lectura y la etiqueta REAL o SIMULADA.# Reglas del proyecto (montana_sos)

## General
- Flutter (Dart 3). Todos los textos de interfaz en español.
- App de dos roles: andinista y rescatista. Roles como enum, sin autenticación.

## Arquitectura
- Clean Architecture + Vertical Slicing: lib/features/<feature>/{data,domain,presentation}, más lib/core y lib/shared.
- Dependencias: presentation -> domain <- data.
- La UI (presentation) NUNCA importa supabase_flutter, sensors_plus, geolocator ni dio. Solo habla con Bloc/Cubit.
- Los repositorios abstractos viven en domain; sus implementaciones en data.
- Los repositorios devuelven Result<T> (Success/Failure). Nunca lanzan excepciones a la UI.
- Inyección de dependencias con get_it en lib/core/di.dart.

## Estado (flutter_bloc + equatable)
- Bloc SOLO para fall_detection (máquina de estados con varios eventos).
- Todo lo demás usa Cubit.
- Estados inmutables con Equatable.

## Servicios
- Supabase sin Auth, clave anon. Tablas: messages, positions, fall_events.
- Mapa: flutter_map + OpenStreetMap, con userAgentPackageName.
- Clima: Open-Meteo con dio (timeouts de 8 s), sin API key.
- Acelerómetro con gravedad: sensors_plus accelerometerEventStream().

## Simulador del sensor
- La pantalla del andinista NO cambia según la fuente sea real o simulada.
- El interruptor, el slider y el botón Simular caída viven en un panel fuera de las pantallas de rol.
- La pantalla solo muestra la lectura y la etiqueta REAL o SIMULADA.