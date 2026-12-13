import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/care_action_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/state/care_store.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('04 shows before → after and sends the note', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    String? sentNote;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: CareActionScreen(
        buddy: MockBuddies.milo,
        item: MockCareItems.dinner,
        onSend: (n) => sentNote = n,
      ),
    ));

    expect(find.text('send dinner to milo'), findsOneWidget);
    expect(find.text('35% to 75%'), findsOneWidget);
    expect(
      find.text('100% goes straight to green hills shelter for milo\'s evening meal.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), 'good boy');
    await tester.pump();
    expect(find.text('8 / 500'), findsOneWidget);

    await tester.tap(find.text('send care · \$5'));
    expect(sentNote, 'good boy');
  });

  test('sending care updates the bar and records the order', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(buddiesProvider.notifier)
        .sendCare('milo', MockCareItems.dinner, note: '  ');

    expect(container.read(buddyProvider('milo')).hunger, 75);
    final sent = container.read(sentCareProvider);
    expect(sent.single.item.id, 'dinner');
    expect(sent.single.note, isNull); // blank note is dropped
  });
}
