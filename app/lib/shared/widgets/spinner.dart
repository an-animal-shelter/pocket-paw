import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

class Spinner extends StatelessWidget {
  const Spinner({super.key, this.size = 18, this.track = AppColors.cream});

  final double size;
  final Color track;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: size / 7,
        color: AppColors.terracotta,
        backgroundColor: track,
      ),
    );
  }
}

/// Main button while something is in progress: a spinner, and taps do nothing.
class LockedButton extends StatelessWidget {
  const LockedButton({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      style: FilledButton.styleFrom(
        disabledBackgroundColor: AppColors.sand,
        disabledForegroundColor: AppColors.stone,
      ),
      onPressed: null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Spinner(),
          const SizedBox(width: 10),
          Text(label),
        ],
      ),
    );
  }
}
