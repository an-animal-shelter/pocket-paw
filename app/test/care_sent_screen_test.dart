import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/care_sent_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/models/care_rules.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('05 shows result and the save prompt', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    var later = false;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: CareSentScreen(
        buddy: CareRules.apply(MockBuddies.milo, MockCareItems.dinner),
        item: MockCareItems.dinner,
        onSeeUpdates: () {},
        onBackToBuddies: () {},
        showSavePrompt: true,
        onMaybeLater: () => later = true,
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('yay! milo\'s dinner is on the way'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('keep your progress forever'), findsOneWidget);

    await tester.tap(find.text('maybe later'));
    expect(later, isTrue);
  });
}
