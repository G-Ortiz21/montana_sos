import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/app_role.dart';
import 'andinista_page.dart';
import 'rescatista_page.dart';
import 'role_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Montaña SOS')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton(
                onPressed: () {
                  context.read<RoleCubit>().selectRole(AppRole.andinista);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AndinistaPage(),
                    ),
                  );
                },
                child: const Text('Entrar como andinista'),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  context.read<RoleCubit>().selectRole(AppRole.rescatista);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const RescatistaPage(),
                    ),
                  );
                },
                child: const Text('Entrar como rescatista'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
