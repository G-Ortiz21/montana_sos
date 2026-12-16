import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../chat/presentation/chat_view.dart';
import '../../location/domain/location_repository.dart';
import '../../location/presentation/location_cubit.dart';
import '../../location/presentation/location_state.dart';
import '../domain/app_role.dart';
import '../../../core/di.dart';

class AndinistaPage extends StatelessWidget {
  const AndinistaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocationCubit(getIt<LocationRepository>())..start(),
      child: Scaffold(
        appBar: AppBar(title: const Text('Andinista')),
        body: Column(
          children: [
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
    );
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
