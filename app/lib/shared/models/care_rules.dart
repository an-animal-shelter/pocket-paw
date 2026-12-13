import 'buddy.dart';
import 'care_item.dart';

/// How care changes a buddy's bars. Single source of truth for UI and QA.
abstract final class CareRules {
  static const max = 100;

  /// New value of one stat after [item]; never above 100%.
  static int applyToValue(int current, CareItem item) {
    if (item.fullIfAtLeastHalf && current >= 50) return max;
    final next = current + item.boost;
    return next > max ? max : next;
  }

  static int currentValue(Buddy buddy, CareStat stat) => switch (stat) {
        CareStat.hunger => buddy.hunger,
        CareStat.health => buddy.health,
        CareStat.mood => buddy.mood,
      };

  /// Buddy after [item] is sent, e.g. hunger 35% → 75% for a bowl of dinner.
  static Buddy apply(Buddy buddy, CareItem item) {
    final next = applyToValue(currentValue(buddy, item.stat), item);
    return switch (item.stat) {
      CareStat.hunger => buddy.copyWith(hunger: next),
      CareStat.health => buddy.copyWith(health: next),
      CareStat.mood => buddy.copyWith(mood: next),
    };
  }

  /// The bar that needs help most (lowest value; ties go hunger → health → mood).
  static CareStat neediestStat(Buddy buddy) {
    var best = CareStat.hunger;
    for (final stat in CareStat.values) {
      if (currentValue(buddy, stat) < currentValue(buddy, best)) best = stat;
    }
    return best;
  }
}
