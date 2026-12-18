import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/buddy_profile_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/models/care_item.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('profile shows bars and care options', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    CareItem? tapped;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: BuddyProfileScreen(
        buddy: MockBuddies.milo,
        onCareTap: (i) => tapped = i,
      ),
    ));

    expect(find.text('milo'), findsOneWidget);
    expect(find.text('35%'), findsOneWidget);
    expect(find.text('care for milo'), findsOneWidget);
    expect(find.text('bowl of dinner'), findsOneWidget);

    // The last row can be below the fold.
    await tester.ensureVisible(find.text('squeaky toy'));
    await tester.pump();
    await tester.tap(find.text('squeaky toy'));
    expect(tapped?.id, 'squeaky_toy');
  });
}
