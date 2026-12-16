import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/di.dart';
import 'features/fall_detection/domain/accelerometer_repository.dart';
import 'features/role_selection/presentation/home_page.dart';
import 'features/role_selection/presentation/role_cubit.dart';
import 'shared/sensor_mode_cubit.dart';
import 'shared/simulator_panel.dart';

final _simulatorPanelVisibility = ValueNotifier(true);
final _simulatorPanelRouteObserver = _SimulatorPanelRouteObserver(
  _simulatorPanelVisibility,
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  setupDi();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => RoleCubit()),
        BlocProvider(
          create: (_) => SensorModeCubit(getIt<AccelerometerRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'Montaña SOS',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.blue)),
        navigatorObservers: [_simulatorPanelRouteObserver],
        builder: (_, child) => Stack(
          fit: StackFit.expand,
          children: [
            child ?? const SizedBox.shrink(),
            Positioned.fill(
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (_) => ValueListenableBuilder<bool>(
                      valueListenable: _simulatorPanelVisibility,
                      builder: (context, isVisible, _) {
                        if (!isVisible) return const SizedBox.shrink();
                        return const Align(
                          alignment: Alignment.bottomRight,
                          child: SafeArea(
                            child: Padding(
                              padding: EdgeInsets.all(12),
                              child: SimulatorPanel(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        home: const HomePage(),
      ),
    );
  }
}

class _SimulatorPanelRouteObserver extends NavigatorObserver {
  _SimulatorPanelRouteObserver(this._visibility);

  final ValueNotifier<bool> _visibility;
  var _popupRouteCount = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PopupRoute) {
      _popupRouteCount++;
      _visibility.value = false;
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (route is PopupRoute && _popupRouteCount > 0) {
      _popupRouteCount--;
      _visibility.value = _popupRouteCount == 0;
    }
  }
}
