import 'package:material_ui/material_ui.dart';

/// Colored part of a progress bar. Must be placed inside a [Stack].
///
/// Takes the full height of the stack explicitly: a [FractionallySizedBox]
/// with only a width factor collapses to zero height there, which made the
/// fill invisible.
class BarFill extends StatelessWidget {
  const BarFill({super.key, required this.percent, required this.color});

  /// 0–100
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: percent.clamp(0, 100) / 100,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
      ),
    );
  }
}
