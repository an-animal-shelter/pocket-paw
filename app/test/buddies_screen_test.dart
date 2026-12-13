import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/buddies_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: BuddiesScreen(buddies: MockBuddies.all)),
        ),
      );

  testWidgets('cats filter shows only cats', (tester) async {
    await pump(tester);
    await tester.tap(find.text('cats'));
    await tester.pumpAndSettle();

    expect(find.text('luna'), findsOneWidget);
    expect(find.text('cleo'), findsOneWidget);
    expect(find.text('milo'), findsNothing);
  });

  testWidgets('urgent care shows hunger or health below 50%', (tester) async {
    await pump(tester);
    expect(find.text('3'), findsOneWidget); // badge on the chip

    await tester.tap(find.text('urgent care'));
    await tester.pumpAndSettle();

    expect(find.text('milo'), findsOneWidget);
    expect(find.text('luna'), findsOneWidget);
    expect(find.text('cleo'), findsOneWidget);
    expect(find.text('archie'), findsNothing);
    expect(find.text('bruno'), findsNothing);
  });
}
