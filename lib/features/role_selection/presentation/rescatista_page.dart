import 'package:material_ui/material_ui.dart';

import '../../chat/presentation/chat_view.dart';
import '../domain/app_role.dart';

class RescatistaPage extends StatelessWidget {
  const RescatistaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rescatista')),
      body: Column(
        children: [
          const Expanded(child: ChatView(role: AppRole.rescatista)),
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
