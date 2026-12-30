import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock.dart';
import '../models/buddy.dart';
import '../models/care_item.dart';
import '../models/care_rules.dart';
import '../models/sent_care.dart';

/// All buddies with their live bars. TEMP: starts from mock data, in memory.
class BuddiesNotifier extends Notifier<List<Buddy>> {
  @override
  List<Buddy> build() => MockBuddies.all;

  /// Applies care rules and records the order. Call only once the order is
  /// confirmed; an [orderId] that is already recorded is ignored.
  /// TODO(payments): charge before applying once payments exist.
  void sendCare(
    String buddyId,
    CareItem item, {
    String? note,
    String? orderId,
  }) {
    final recorded = ref.read(sentCareProvider);
    if (orderId != null && recorded.any((c) => c.orderId == orderId)) return;

    state = [
      for (final b in state) b.id == buddyId ? CareRules.apply(b, item) : b,
    ];
    ref.read(sentCareProvider.notifier).add(SentCare(
          orderId: orderId,
          buddyId: buddyId,
          item: item,
          sentAt: DateTime.now(),
          note: (note == null || note.trim().isEmpty) ? null : note.trim(),
        ));
  }

  /// QA tools only: sets one bar directly, bypassing care rules.
  void setStat(String buddyId, CareStat stat, int value) {
    final v = value.clamp(0, CareRules.max);
    state = [
      for (final b in state)
        if (b.id != buddyId)
          b
        else
          switch (stat) {
            CareStat.hunger => b.copyWith(hunger: v),
            CareStat.health => b.copyWith(health: v),
            CareStat.mood => b.copyWith(mood: v),
          },
    ];
  }

  /// QA tools only: back to the starting values.
  void resetStats(String buddyId) {
    state = [
      for (final b in state) b.id == buddyId ? MockBuddies.byId(buddyId) : b,
    ];
  }
}

final buddiesProvider =
    NotifierProvider<BuddiesNotifier, List<Buddy>>(BuddiesNotifier.new);

final buddyProvider = Provider.family<Buddy, String>(
  (ref, id) => ref.watch(buddiesProvider).firstWhere((b) => b.id == id),
);

/// Care sent in this session, newest first.
class SentCareNotifier extends Notifier<List<SentCare>> {
  @override
  List<SentCare> build() => const [];

  void add(SentCare care) => state = [care, ...state];
}

final sentCareProvider =
    NotifierProvider<SentCareNotifier, List<SentCare>>(SentCareNotifier.new);

/// Whether 05 shows "keep your progress forever".
/// Hidden after "maybe later" for this session.
/// TODO(auth): also hide once the user has a saved (signed-in) account.
class SavePromptNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void dismiss() => state = false;
}

final savePromptProvider =
    NotifierProvider<SavePromptNotifier, bool>(SavePromptNotifier.new);
