import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/care_action_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/state/care_sender.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  Future<List<String>> pump(WidgetTester tester, CarePhase phase) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final sent = <String>[];
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: CareActionScreen(
        buddy: MockBuddies.milo,
        item: MockCareItems.dinner,
        send: CareSendState(phase: phase, note: 'blue bowl'),
        onSend: sent.add,
      ),
    ));
    return sent;
  }

  testWidgets('4a locks the button and the note', (tester) async {
    final sent = await pump(tester, CarePhase.sending);

    expect(find.text('sending dinner to milo'), findsOneWidget);
    expect(find.text('35% → 75%'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);

    await tester.tap(find.text('sending...'));
    expect(sent, isEmpty);
  });

  testWidgets('4b keeps the choice and note, and retries', (tester) async {
    final sent = await pump(tester, CarePhase.failed);

    expect(find.text('couldn\'t send your care'), findsOneWidget);
    expect(find.text('bowl of dinner'), findsOneWidget);
    expect(find.text('still 35%'), findsOneWidget);
    expect(find.text('blue bowl'), findsOneWidget);

    await tester.tap(find.text('try again · \$5'));
    expect(sent, ['blue bowl']);
  });

  testWidgets('4c can\'t send again', (tester) async {
    final sent = await pump(tester, CarePhase.checking);

    expect(find.text('checking if your care went through'), findsOneWidget);
    expect(find.text('back to milo'), findsOneWidget);

    await tester.tap(find.text('checking...'));
    expect(sent, isEmpty);
  });
}
