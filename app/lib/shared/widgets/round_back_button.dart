import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// White circle with a chevron, used on top of photos and on cream.
class RoundBackButton extends StatelessWidget {
  const RoundBackButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      shadowColor: const Color(0x332D2926),
      elevation: 2,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.chevron_left_rounded, color: AppColors.ink, size: 26),
        ),
      ),
    );
  }
}
