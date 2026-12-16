import 'package:material_ui/material_ui.dart';

import '../../chat/presentation/chat_view.dart';
import '../domain/app_role.dart';

class AndinistaPage extends StatelessWidget {
  const AndinistaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Andinista')),
      body: Column(
        children: [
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
    );
  }
}
