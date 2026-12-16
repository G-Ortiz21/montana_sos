import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config.dart';
import 'core/di.dart';
import 'features/role_selection/presentation/home_page.dart';
import 'features/role_selection/presentation/role_cubit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );
  setupDi();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RoleCubit(),
      child: MaterialApp(
        title: 'Montaña SOS',
        theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.blue)),
        builder: (_, child) => child ?? const SizedBox.shrink(),
        home: const HomePage(),
      ),
    );
  }
}
