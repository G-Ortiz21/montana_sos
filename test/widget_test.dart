import 'package:get_it/get_it.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:montana_sos/core/result.dart';
import 'package:montana_sos/features/chat/domain/chat_message.dart';
import 'package:montana_sos/features/chat/domain/chat_repository.dart';
import 'package:montana_sos/features/role_selection/domain/app_role.dart';
import 'package:montana_sos/features/role_selection/presentation/role_cubit.dart';
import 'package:montana_sos/main.dart';

final _getIt = GetIt.instance;

void main() {
  setUp(() {
    _getIt.registerSingleton<ChatRepository>(_FakeChatRepository());
  });

  tearDown(() async {
    await _getIt.reset();
  });

  test('RoleCubit stores the selected role', () {
    final cubit = RoleCubit();
    expect(cubit.state, isNull);

    cubit.selectRole(AppRole.andinista);

    expect(cubit.state, AppRole.andinista);
    cubit.close();
  });

  testWidgets('Role pages open, show chat, and return to home', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.text('Entrar como andinista'));
    await tester.pumpAndSettle();
    expect(find.text('Andinista'), findsNWidgets(2));
    expect(find.text('Mensaje del sistema'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('Mensaje del sistema')).style?.fontStyle,
      FontStyle.italic,
    );
    expect(
      tester
          .widget<Align>(
            find
                .ancestor(
                  of: find.text('Mensaje propio'),
                  matching: find.byType(Align),
                )
                .first,
          )
          .alignment,
      Alignment.centerRight,
    );
    expect(
      tester
          .widget<Align>(
            find
                .ancestor(
                  of: find.text('Mensaje ajeno'),
                  matching: find.byType(Align),
                )
                .first,
          )
          .alignment,
      Alignment.centerLeft,
    );

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar como andinista'), findsOneWidget);

    await tester.tap(find.text('Entrar como rescatista'));
    await tester.pumpAndSettle();
    expect(find.text('Rescatista'), findsNWidgets(2));

    await tester.tap(find.text('Salir'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });
}

class _FakeChatRepository implements ChatRepository {
  @override
  Stream<List<ChatMessage>> watchMessages() {
    final now = DateTime.utc(2026);
    return Stream.value([
      ChatMessage(
        id: '1',
        senderRole: 'andinista',
        content: 'Mensaje propio',
        isSystem: false,
        createdAt: now,
      ),
      ChatMessage(
        id: '2',
        senderRole: 'rescatista',
        content: 'Mensaje ajeno',
        isSystem: false,
        createdAt: now,
      ),
      ChatMessage(
        id: '3',
        senderRole: 'sistema',
        content: 'Mensaje del sistema',
        isSystem: true,
        createdAt: now,
      ),
    ]);
  }

  @override
  Future<Result<void>> send(AppRole role, String content) async {
    return const Success<void>(null);
  }

  @override
  Future<Result<void>> sendSystem(String content) async {
    return const Success<void>(null);
  }
}
