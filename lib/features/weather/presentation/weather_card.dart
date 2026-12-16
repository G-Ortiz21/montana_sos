import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../location/domain/position_data.dart';
import '../../map/presentation/map_cubit.dart';
import '../../map/presentation/map_state.dart';
import 'weather_cubit.dart';
import 'weather_state.dart';

class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key});

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  bool _hasLoadedInitialWeather = false;
  bool _scheduledInitialCheck = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scheduledInitialCheck) return;
    _scheduledInitialCheck = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadForFirstPosition(context.read<MapCubit>().state.position);
      }
    });
  }

  void _loadForFirstPosition(PositionData? position) {
    if (position == null || _hasLoadedInitialWeather) return;
    _hasLoadedInitialWeather = true;
    unawaited(context.read<WeatherCubit>().load(position));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapCubit, MapState>(
      listenWhen: (_, current) => current.position != null,
      listener: (context, state) => _loadForFirstPosition(state.position),
      child: BlocBuilder<MapCubit, MapState>(
        builder: (context, mapState) {
          final position = mapState.position;
          return Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: position == null
                  ? const Center(
                      child: Text('Esperando posición del andinista'),
                    )
                  : BlocBuilder<WeatherCubit, WeatherState>(
                      builder: (context, weatherState) {
                        return _WeatherContent(
                          state: weatherState,
                          onRefresh: weatherState is WeatherLoading
                              ? null
                              : () => unawaited(
                                  context.read<WeatherCubit>().load(position),
                                ),
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.state, required this.onRefresh});

  final WeatherState state;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final Widget details = switch (state) {
      WeatherLoading() => const Text('Consultando clima...'),
      WeatherLoaded(:final weather) => Wrap(
        spacing: 16,
        children: [
          Text('Temperatura: ${weather.temperatureC.toStringAsFixed(1)} °C'),
          Text('Viento: ${weather.windSpeedKmh.toStringAsFixed(1)} km/h'),
        ],
      ),
      WeatherError(:final message) => Text(message),
    };

    final Widget action = switch (state) {
      WeatherError() => TextButton(
        onPressed: onRefresh,
        child: const Text('Reintentar'),
      ),
      _ => TextButton(
        onPressed: onRefresh,
        child: const Text('Actualizar'),
      ),
    };

    return Row(
      children: [
        Expanded(child: details),
        action,
      ],
    );
  }
}
