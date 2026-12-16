import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'map_cubit.dart';
import 'map_state.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final _mapController = MapController();
  bool _mapReady = false;

  @override
  Widget build(BuildContext context) {
    return BlocListener<MapCubit, MapState>(
      listenWhen: (previous, current) =>
          current.position != null && previous.position != current.position,
      listener: (context, state) {
        final position = state.position;
        if (_mapReady && position != null) {
          _mapController.move(
            LatLng(position.lat, position.lng),
            _mapController.camera.zoom,
          );
        }
      },
      child: BlocBuilder<MapCubit, MapState>(
        builder: (context, state) {
          final position = state.position;
          if (position == null) {
            return Center(
              child: Text(
                state.errorMessage == null
                    ? 'Esperando posición del andinista'
                    : 'No se pudo cargar la ubicación: ${state.errorMessage}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final center = LatLng(position.lat, position.lng);
          return FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 15,
              onMapReady: () => _mapReady = true,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.guias.montana_sos',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 48,
                    height: 48,
                    alignment: Alignment.bottomCenter,
                    child: const Icon(
                      Icons.person_pin_circle,
                      color: Colors.red,
                      size: 44,
                    ),
                  ),
                ],
              ),
              Align(
                alignment: Alignment.bottomRight,
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),
              ),
              if (state.errorMessage != null)
                Align(
                  alignment: Alignment.topCenter,
                  child: Material(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Error al actualizar la ubicación: '
                        '${state.errorMessage}',
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
