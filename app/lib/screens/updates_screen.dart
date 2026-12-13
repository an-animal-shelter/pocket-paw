import 'package:material_ui/material_ui.dart';

import '../shared/models/buddy.dart';
import '../shared/models/care_update.dart';
import '../shared/models/sent_care.dart';
import '../shared/utils/time_ago.dart';
import '../shared/widgets/buddy_photo.dart';
import '../shared/widgets/dashed_border.dart';
import '../theme/app_theme.dart';

/// 06 updates feed — "pocket updates".
class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({
    super.key,
    required this.updates,
    required this.pending,
    required this.buddies,
  });

  /// Photo reports from shelters.
  final List<CareUpdate> updates;

  /// Care sent in this session that has no photo report yet.
  final List<SentCare> pending;

  /// For names and avatars.
  final List<Buddy> buddies;

  Buddy? _buddy(String id) {
    for (final b in buddies) {
      if (b.id == id) return b;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final reports = [...updates]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        children: [
          const Text(
            'pocket updates',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 20),
          // Newest first: what you just sent sits on top.
          for (final p in pending) ...[
            _PendingCard(
              name: _buddy(p.buddyId)?.name ?? p.buddyId,
              when: timeAgo(p.sentAt, now: now),
              itemTitle: p.item.title,
            ),
            const SizedBox(height: 14),
          ],
          for (final u in reports) ...[
            _ReportCard(
              update: u,
              buddy: _buddy(u.buddyId),
              when: timeAgo(u.createdAt, now: now),
            ),
            const SizedBox(height: 14),
          ],
          if (pending.isEmpty && reports.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Text(
                'no updates yet. send some care and the shelter will post a photo.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.stone),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({
    required this.update,
    required this.buddy,
    required this.when,
  });

  final CareUpdate update;
  final Buddy? buddy;
  final String when;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (buddy != null)
                BuddyPhoto(path: buddy!.photo, size: 34, circle: true),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      buddy?.name ?? update.buddyId,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      '$when · ${update.shelterName}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 11, color: AppColors.stone),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (update.photo != null) ...[
            const SizedBox(height: 12),
            BuddyPhoto(
              path: update.photo!,
              width: double.infinity,
              height: 190,
              radius: 16,
            ),
          ],
          const SizedBox(height: 12),
          Text(
            update.caption,
            style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.ink),
          ),
          if (update.reportReceived) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.sage,
                borderRadius: BorderRadius.circular(100),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_rounded, size: 12, color: AppColors.white),
                  SizedBox(width: 4),
                  Text(
                    'report received',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PendingCard extends StatelessWidget {
  const _PendingCard({
    required this.name,
    required this.when,
    required this.itemTitle,
  });

  final String name;
  final String when;
  final String itemTitle;

  @override
  Widget build(BuildContext context) {
    return DashedBorder(
      color: AppColors.terracotta,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.sand,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_camera_outlined,
                size: 18,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$name $when',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$itemTitle sent. volunteers will post a photo soon.',
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppColors.stone,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
