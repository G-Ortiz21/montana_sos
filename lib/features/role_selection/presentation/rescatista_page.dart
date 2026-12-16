import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../chat/presentation/chat_view.dart';
import '../../fall_detection/domain/fall_event.dart';
import '../../fall_detection/domain/fall_event_repository.dart';
import '../../fall_detection/presentation/fall_alert_cubit.dart';
import '../../fall_detection/presentation/fall_alert_state.dart';
import '../../map/domain/position_repository.dart';
import '../../map/presentation/map_cubit.dart';
import '../../map/presentation/map_view.dart';
import '../../weather/domain/weather_repository.dart';
import '../../weather/presentation/weather_card.dart';
import '../../weather/presentation/weather_cubit.dart';
import '../domain/app_role.dart';

class RescatistaPage extends StatelessWidget {
  const RescatistaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => MapCubit(getIt<PositionRepository>())),
        BlocProvider(
          create: (_) => FallAlertCubit(getIt<FallEventRepository>()),
        ),
        BlocProvider(
          create: (_) => WeatherCubit(getIt<WeatherRepository>()),
        ),
      ],
      child: const _FallAlertListener(child: _RescatistaScaffold()),
    );
  }
}

class _RescatistaScaffold extends StatelessWidget {
  const _RescatistaScaffold();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rescatista')),
      body: Column(
        children: [
          const Expanded(flex: 3, child: MapView()),
          const WeatherCard(),
          const Expanded(flex: 2, child: ChatView(role: AppRole.rescatista)),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Salir'),
            ),
          ),
        ],
      ),
    );
  }
}

class _FallAlertListener extends StatelessWidget {
  const _FallAlertListener({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FallAlertCubit, FallAlertState>(
      listener: (context, state) {
        switch (state) {
          case FallAlertReceived(:final event):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Theme.of(context).colorScheme.error,
                duration: const Duration(seconds: 20),
                content: _FallAlertMessage(event),
              ),
            );
          case FallAlertError(:final message):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('No se pudieron recibir alertas: $message'),
              ),
            );
          case FallAlertInitial():
            break;
        }
      },
      child: child,
    );
  }
}

class _FallAlertMessage extends StatelessWidget {
  const _FallAlertMessage(this.event);

  final FallEvent event;

  @override
  Widget build(BuildContext context) {
    final localTime = event.createdAt.toLocal();
    final time =
        '${localTime.hour.toString().padLeft(2, '0')}:'
        '${localTime.minute.toString().padLeft(2, '0')}:'
        '${localTime.second.toString().padLeft(2, '0')}';
    final coordinates = event.lat == null || event.lng == null
        ? 'Coordenadas no disponibles'
        : 'Lat: ${event.lat!.toStringAsFixed(5)}, '
              'Lng: ${event.lng!.toStringAsFixed(5)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          'Posible caída del andinista',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        Text('Hora: $time'),
        Text(coordinates),
      ],
    );
  }
}
