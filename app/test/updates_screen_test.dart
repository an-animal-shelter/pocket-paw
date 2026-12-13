import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/updates_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/models/sent_care.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('feed shows pending care and shelter reports', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: UpdatesScreen(
          updates: MockUpdates.all,
          buddies: MockBuddies.all,
          pending: [
            SentCare(
              buddyId: 'milo',
              item: MockCareItems.dinner,
              sentAt: DateTime.now(),
            ),
          ],
        ),
      ),
    ));

    expect(find.text('pocket updates'), findsOneWidget);
    expect(find.text('milo just now'), findsOneWidget);
    expect(find.text('2 hours ago · green hills shelter'), findsOneWidget);
    expect(find.text('report received'), findsWidgets);
  });
}
