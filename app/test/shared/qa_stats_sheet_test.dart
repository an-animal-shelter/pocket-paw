import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/buddy_profile_screen.dart';
import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/models/care_item.dart';
import 'package:pocket_paw/shared/models/care_rules.dart';
import 'package:pocket_paw/shared/qa/qa_stats_sheet.dart';
import 'package:pocket_paw/shared/state/care_store.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('presets, steps and reset change only this buddy', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: QaStatsSheet(buddyId: 'milo')),
      ),
    ));

    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(ValueKey(key)));
      await tester.pump();
      await tester.tap(find.byKey(ValueKey(key)));
      await tester.pump();
    }

    await tap('qa-hunger-59');
    await tap('qa-health-71');
    await tap('qa-mood-50');
    await tap('qa-mood-minus');
    var milo = container.read(buddyProvider('milo'));
    expect((milo.hunger, milo.health, milo.mood), (59, 71, 49));
    expect(container.read(buddyProvider('luna')).hunger, 80);

    await tap('qa-reset');
    milo = container.read(buddyProvider('milo'));
    expect((milo.hunger, milo.health, milo.mood), (35, 85, 70));
  });

  testWidgets('qa button is shown only when enabled', (tester) async {
    Future<void> pump(VoidCallback? onQaTap) => tester.pumpWidget(MaterialApp(
          theme: AppTheme.light,
          home: BuddyProfileScreen(buddy: MockBuddies.milo, onQaTap: onQaTap),
        ));

    await pump(null);
    expect(find.text('qa'), findsNothing);

    var opened = false;
    await pump(() => opened = true);
    await tester.tap(find.text('qa'));
    expect(opened, isTrue);
  });

  test('care rules at the boundary values', () {
    void check(CareItem item, Map<int, int> cases) => cases.forEach(
          (from, to) => expect(
            CareRules.applyToValue(from, item),
            to,
            reason: '${item.title} from $from%',
          ),
        );

    check(MockCareItems.dinner, {59: 99, 60: 100, 61: 100});
    check(MockCareItems.vitamins, {69: 99, 70: 100, 71: 100});
    check(MockCareItems.vetCheckup, {49: 99, 50: 100, 51: 100});
    check(MockCareItems.squeakyToy, {49: 99, 50: 100, 51: 100});
  });
}
