import 'package:flutter_test/flutter_test.dart';

import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/models/care_rules.dart';
import 'package:pocket_paw/shared/utils/time_ago.dart';

void main() {
  group('care rules', () {
    test('dinner adds +40% hunger', () {
      expect(CareRules.apply(MockBuddies.milo, MockCareItems.dinner).hunger, 75);
    });

    test('bars never go above 100%', () {
      final full = MockBuddies.luna.copyWith(hunger: 80);
      expect(CareRules.apply(full, MockCareItems.dinner).hunger, 100);
    });

    test('vitamins add +30% health', () {
      expect(CareRules.apply(MockBuddies.luna, MockCareItems.vitamins).health, 75);
    });

    test('vet checkup: +50% below half, 100% from half up', () {
      final weak = MockBuddies.luna.copyWith(health: 30);
      expect(CareRules.apply(weak, MockCareItems.vetCheckup).health, 80);
      expect(CareRules.apply(MockBuddies.bruno, MockCareItems.vetCheckup).health, 100);
    });

    test('squeaky toy adds +50% mood', () {
      expect(CareRules.apply(MockBuddies.archie, MockCareItems.squeakyToy).mood, 90);
    });
  });

  test('urgent care = hunger < 50% or health < 50%', () {
    final urgent = MockBuddies.all.where((b) => b.needsUrgentCare).map((b) => b.id);
    expect(urgent, ['milo', 'luna', 'cleo']);
  });

  test('mock text is everything lowercase', () {
    final texts = [
      for (final b in MockBuddies.all) ...[b.name, b.breed, b.shelterName, b.description, b.status.label],
      for (final u in MockUpdates.all) ...[u.shelterName, u.caption],
      for (final c in MockCareItems.all) ...[c.title, c.effectLabel, c.actionTitle, c.sendingTitle],
    ];
    for (final t in texts) {
      expect(t, t.toLowerCase(), reason: '"$t" must be lowercase');
    }
  });

  test('every update has a shelter, caption and time', () {
    final now = DateTime.now();
    for (final u in MockUpdates.all) {
      expect(u.shelterName, isNotEmpty);
      expect(u.caption, isNotEmpty);
      expect(timeAgo(u.createdAt, now: now), timeAgo(u.createdAt, now: now).toLowerCase());
    }
    expect(timeAgo(now.subtract(const Duration(hours: 2)), now: now), '2 hours ago');
  });
}
