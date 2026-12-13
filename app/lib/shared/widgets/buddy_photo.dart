import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// Rounded animal photo with a paw fallback while the file is missing.
class BuddyPhoto extends StatelessWidget {
  const BuddyPhoto({
    super.key,
    required this.path,
    this.size,
    this.width,
    this.height,
    this.radius = 14,
    this.circle = false,
  });

  final String path;
  final double? size;
  final double? width;
  final double? height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final w = width ?? size;
    final h = height ?? size;
    final image = Image.asset(
      path,
      width: w,
      height: h,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        width: w,
        height: h,
        color: AppColors.cream,
        alignment: Alignment.center,
        child: const Icon(Icons.pets_rounded, color: AppColors.stone),
      ),
    );
    return circle
        ? ClipOval(child: image)
        : ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}
