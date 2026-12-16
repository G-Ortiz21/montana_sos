import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di.dart';
import '../../chat/presentation/chat_view.dart';
import '../../chat/domain/chat_repository.dart';
import '../../fall_detection/domain/accelerometer_repository.dart';
import '../../fall_detection/domain/fall_detection_event.dart';
import '../../fall_detection/domain/fall_detection_state.dart';
import '../../fall_detection/domain/fall_event_repository.dart';
import '../../fall_detection/domain/sensor_mode.dart';
import '../../fall_detection/presentation/fall_detection_bloc.dart';
import '../../location/domain/location_repository.dart';
import '../../location/presentation/location_cubit.dart';
import '../../location/presentation/location_state.dart';
import '../domain/app_role.dart';

class AndinistaPage extends StatelessWidget {
  const AndinistaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => LocationCubit(getIt<LocationRepository>())..start(),
        ),
        BlocProvider(
          create: (_) => FallDetectionBloc(
            accelerometerRepository: getIt<AccelerometerRepository>(),
            locationRepository: getIt<LocationRepository>(),
            chatRepository: getIt<ChatRepository>(),
            fallEventRepository: getIt<FallEventRepository>(),
          ),
        ),
      ],
      child: _FallCountdownListener(
        child: Scaffold(
          appBar: AppBar(title: const Text('Andinista')),
          body: Column(
            children: [
              const _AccelerometerStatus(),
              const _LocationStatus(),
              const Expanded(child: ChatView(role: AppRole.andinista)),
              Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Salir'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccelerometerStatus extends StatelessWidget {
  const _AccelerometerStatus();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FallDetectionBloc, FallDetectionState>(
      builder: (context, state) {
        final double reading;
        final SensorMode mode;
        if (state is Monitoring) {
          reading = state.reading;
          mode = state.mode;
        } else {
          final countdown = state as CountingDown;
          reading = countdown.reading;
          mode = countdown.mode;
        }
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${reading.toStringAsFixed(2)} m/s²',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Chip(label: Text(mode == SensorMode.real ? 'REAL' : 'SIMULADA')),
            ],
          ),
        );
      },
    );
  }
}

class _FallCountdownListener extends StatefulWidget {
  const _FallCountdownListener({required this.child});

  final Widget child;

  @override
  State<_FallCountdownListener> createState() => _FallCountdownListenerState();
}

class _FallCountdownListenerState extends State<_FallCountdownListener> {
  bool _isDialogOpen = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<FallDetectionBloc, FallDetectionState>(
      listenWhen: (previous, current) =>
          (current is CountingDown && previous is! CountingDown) ||
          (previous is CountingDown && current is Monitoring),
      listener: (context, state) {
        if (state is CountingDown && !_isDialogOpen) {
          _isDialogOpen = true;
          unawaited(_openCountdownDialog(context));
        } else if (state is Monitoring && _isDialogOpen) {
          _isDialogOpen = false;
          Navigator.of(context, rootNavigator: true).pop();
        }
      },
      child: widget.child,
    );
  }

  Future<void> _openCountdownDialog(BuildContext context) async {
    final bloc = context.read<FallDetectionBloc>();
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: BlocBuilder<FallDetectionBloc, FallDetectionState>(
            builder: (context, state) {
              if (state is! CountingDown) {
                return const SizedBox.shrink();
              }

              return PopScope(
                canPop: false,
                child: AlertDialog(
                  title: const Text('Posible caída detectada'),
                  content: Text(
                    '¿Estás bien? Confirma en ${state.secondsLeft} segundos '
                    'o se avisará al equipo de rescate.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => bloc.add(const ImOkPressed()),
                      child: const Text('Estoy bien'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
    } finally {
      _isDialogOpen = false;
    }
  }
}

class _LocationStatus extends StatelessWidget {
  const _LocationStatus();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationCubit, LocationState>(
      builder: (context, state) {
        return switch (state) {
          LocationInitial() => const LinearProgressIndicator(),
          LocationGranted(:final errorMessage) => _LocationNotice(
            icon: errorMessage == null ? Icons.location_on : Icons.warning,
            message: errorMessage == null
                ? 'Tu ubicación se comparte con el equipo de rescate.'
                : 'No se pudo actualizar la ubicación: $errorMessage',
          ),
          LocationDenied(:final errorMessage) => _LocationNotice(
            icon: Icons.location_off,
            message: [
              'La ubicación es necesaria para que el rescatista pueda ver '
                  'dónde estás y ayudarte.',
              ?errorMessage,
            ].join('\n'),
          ),
        };
      },
    );
  }
}

class _LocationNotice extends StatelessWidget {
  const _LocationNotice({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
