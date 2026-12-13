import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../models/care_item.dart';

/// Round picture of a care item; falls back to an icon until art is added.
class CareIcon extends StatelessWidget {
  const CareIcon(this.item, {super.key, this.size = 32, this.radius});

  final CareItem item;
  final double size;

  /// Null = circle; otherwise a rounded square with this radius.
  final double? radius;

  IconData get _fallback => switch (item.stat) {
        CareStat.hunger => Icons.rice_bowl_rounded,
        CareStat.health => item.fullIfAtLeastHalf
            ? Icons.medical_services_rounded
            : Icons.medication_rounded,
        CareStat.mood => Icons.sports_baseball_rounded,
      };

  Color get _tint => switch (item.stat) {
        CareStat.hunger => AppColors.terracotta,
        CareStat.health => AppColors.sage,
        CareStat.mood => AppColors.honey,
      };

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
        item.icon,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: size,
          height: size,
          color: AppColors.cream,
          alignment: Alignment.center,
          child: Icon(_fallback, size: size * 0.55, color: _tint),
        ),
    );
    return radius == null
        ? ClipOval(child: image)
        : ClipRRect(borderRadius: BorderRadius.circular(radius!), child: image);
  }
}
