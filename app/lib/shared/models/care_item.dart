/// Which bar a care item fills.
enum CareStat { hunger, health, mood }

/// Something the user can send to a buddy ("bowl of dinner", "vet checkup").
class CareItem {
  const CareItem({
    required this.id,
    required this.title,
    required this.effectLabel,
    required this.priceUsd,
    required this.icon,
    required this.stat,
    required this.boost,
    required this.actionTitle,
    required this.sendingTitle,
    required this.purpose,
    required this.sentTitle,
    required this.sentSubtitle,
    this.fullIfAtLeastHalf = false,
  });

  final String id;
  final String title;

  /// Short line under the title, e.g. "fills hunger +40%".
  final String effectLabel;
  final int priceUsd;

  /// Asset path of the round item picture.
  final String icon;

  final CareStat stat;

  /// Percent added to [stat].
  final int boost;

  /// Vet checkup rule: when the stat is already >= 50%, it becomes 100%.
  final bool fullIfAtLeastHalf;

  /// Copy templates, `{name}` is replaced with the buddy's name.
  /// 04: "send dinner to {name}"
  final String actionTitle;

  /// 4a: "sending dinner to {name}"
  final String sendingTitle;

  /// 04: "100% goes straight to `<shelter>` for {purpose}." — "{name}'s evening meal"
  final String purpose;

  /// 05: "yay! {name}'s dinner is on the way"
  final String sentTitle;

  /// 05: "our volunteers will snap a photo once the bowl is full."
  final String sentSubtitle;

  String get priceLabel => '\$$priceUsd';

  static String fill(String template, String name) =>
      template.replaceAll('{name}', name);
}
