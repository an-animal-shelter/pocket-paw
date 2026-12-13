import 'care_item.dart';

/// Care the user just sent; shows as "milo just now" in updates until the
/// shelter posts the photo report.
class SentCare {
  const SentCare({
    required this.buddyId,
    required this.item,
    required this.sentAt,
    this.note,
  });

  final String buddyId;
  final CareItem item;
  final DateTime sentAt;

  /// Optional note for the shelter team (max 500 chars).
  final String? note;
}
