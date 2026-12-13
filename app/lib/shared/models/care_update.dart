/// A photo/video report from the shelter in the "pocket updates" feed.
class CareUpdate {
  const CareUpdate({
    required this.id,
    required this.buddyId,
    required this.shelterName,
    required this.caption,
    required this.createdAt,
    this.photo,
    this.reportReceived = false,
  });

  final String id;
  final String buddyId;

  /// Lowercase, e.g. "green hills shelter".
  final String shelterName;

  /// Lowercase caption written by the shelter.
  final String caption;
  final DateTime createdAt;

  /// Null while volunteers haven't posted the photo yet.
  final String? photo;
  final bool reportReceived;
}
