import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/care_action_screen.dart';
import 'package:pocket_paw/screens/care_sent_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/widgets/bar_fill.dart';
import 'package:pocket_paw/shared/widgets/stat_bar.dart';
import 'package:pocket_paw/theme/app_theme.dart';

/// Size of the colored part itself.
Size _fill(WidgetTester tester, [int index = 0]) => tester.getSize(
      find.descendant(
        of: find.byType(BarFill).at(index),
        matching: find.byType(DecoratedBox),
      ),
    );

void main() {
  for (final value in [0, 35, 100]) {
    testWidgets('bar is visibly filled to $value%', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Center(
          child: SizedBox(
            width: 200,
            child: StatBar(
              label: 'hunger',
              value: value,
              color: AppColors.terracotta,
            ),
          ),
        ),
      ));

      expect(_fill(tester).height, 8);
      expect(_fill(tester).width, closeTo(200 * value / 100, 0.01));
    });
  }

  testWidgets('04 and 05 bars are filled too', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: CareActionScreen(
        buddy: MockBuddies.milo,
        item: MockCareItems.dinner,
        onSend: (_) {},
      ),
    ));
    final after = _fill(tester);
    final before = _fill(tester, 1);
    expect(after.height, 10);
    expect(before.height, 10);
    expect(before.width / after.width, closeTo(35 / 75, 0.01));

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: CareSentScreen(
        buddy: MockBuddies.milo,
        item: MockCareItems.dinner,
        onSeeUpdates: () {},
        onBackToBuddies: () {},
      ),
    ));
    await tester.pumpAndSettle();
    expect(_fill(tester).height, 10);
    expect(_fill(tester).width, greaterThan(0));
  });
}
