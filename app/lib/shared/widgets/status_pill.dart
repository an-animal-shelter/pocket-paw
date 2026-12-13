import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../models/buddy.dart';

/// Colored badge: hungry / needs meds / needs checkup / feeling playful.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final BuddyStatus status;

  static (Color bg, Color fg) colorsFor(BuddyStatus s) => switch (s) {
        BuddyStatus.hungry => (AppColors.terracotta, AppColors.white),
        BuddyStatus.needsMeds => (AppColors.sage, AppColors.white),
        BuddyStatus.needsCheckup => (AppColors.sage, AppColors.white),
        BuddyStatus.playful => (AppColors.honey, AppColors.ink),
      };

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = colorsFor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        status.label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}
