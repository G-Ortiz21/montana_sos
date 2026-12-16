import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../features/fall_detection/domain/sensor_mode.dart';
import 'sensor_mode_cubit.dart';

class SimulatorPanel extends StatefulWidget {
  const SimulatorPanel({super.key});

  @override
  State<SimulatorPanel> createState() => _SimulatorPanelState();
}

class _SimulatorPanelState extends State<SimulatorPanel> {
  static const _initialValue = 9.8;

  bool _isExpanded = false;
  double _simulatedValue = _initialValue;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SensorModeCubit, SensorMode>(
      builder: (context, mode) {
        final isSimulated = mode == SensorMode.simulated;
        return Material(
          elevation: 8,
          color: Theme.of(context).colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: SizedBox(
              width: _isExpanded ? 300 : null,
              child: _isExpanded
                  ? _buildExpandedPanel(context, isSimulated)
                  : _buildCollapsedPanel(mode),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCollapsedPanel(SensorMode mode) {
    return TextButton.icon(
      onPressed: () => setState(() => _isExpanded = true),
      icon: const Icon(Icons.tune),
      label: Text('Sensor: ${mode == SensorMode.real ? 'Real' : 'Simulado'}'),
    );
  }

  Widget _buildExpandedPanel(BuildContext context, bool isSimulated) {
    final modeCubit = context.read<SensorModeCubit>();
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Simulador de sensor',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                tooltip: 'Contraer simulador',
                onPressed: () => setState(() => _isExpanded = false),
                icon: const Icon(Icons.expand_more),
              ),
            ],
          ),
          SwitchListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: const Text('Sensor real / Simulado'),
            subtitle: Text(isSimulated ? 'Simulado activo' : 'Real activo'),
            value: isSimulated,
            onChanged: (enabled) {
              modeCubit.setMode(
                enabled ? SensorMode.simulated : SensorMode.real,
              );
            },
          ),
          Text('Magnitud: ${_simulatedValue.toStringAsFixed(1)} m/s²'),
          Slider(
            min: 0,
            max: 40,
            value: _simulatedValue,
            onChanged: isSimulated
                ? (value) {
                    setState(() => _simulatedValue = value);
                    modeCubit.setSimulatedValue(value);
                  }
                : null,
          ),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: isSimulated ? modeCubit.simulateFall : null,
              child: const Text('Simular caída'),
            ),
          ),
        ],
      ),
    );
  }
}
