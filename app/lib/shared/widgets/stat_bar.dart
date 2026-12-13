import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';

/// "hunger ........ 35%" with a rounded progress bar below.
class StatBar extends StatelessWidget {
  const StatBar({
    super.key,
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;

  /// 0–100
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontSize: 13, color: AppColors.ink);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: textStyle),
            const Spacer(),
            Text('$value%', style: textStyle),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(100),
          child: SizedBox(
            height: 8,
            child: Stack(
              children: [
                const Positioned.fill(child: ColoredBox(color: AppColors.sand)),
                FractionallySizedBox(
                  widthFactor: value.clamp(0, 100) / 100,
                  child: ColoredBox(color: color),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
