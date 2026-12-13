import 'package:material_ui/material_ui.dart';

import '../shared/models/buddy.dart';
import '../shared/models/care_item.dart';
import '../shared/models/care_rules.dart';
import '../shared/widgets/buddy_photo.dart';
import '../theme/app_theme.dart';

/// 05 care sent — "yay! milo's dinner is on the way" + save-progress prompt.
class CareSentScreen extends StatelessWidget {
  const CareSentScreen({
    super.key,
    required this.buddy,
    required this.item,
    required this.onSeeUpdates,
    required this.onBackToBuddies,
    this.showSavePrompt = false,
    this.onSaveForever,
    this.onMaybeLater,
  });

  /// Buddy *after* care was applied.
  final Buddy buddy;
  final CareItem item;
  final VoidCallback onSeeUpdates;
  final VoidCallback onBackToBuddies;

  final bool showSavePrompt;
  final VoidCallback? onSaveForever;
  final VoidCallback? onMaybeLater;

  @override
  Widget build(BuildContext context) {
    final value = CareRules.currentValue(buddy, item.stat);
    final color = switch (item.stat) {
      CareStat.hunger => AppColors.terracotta,
      CareStat.health => AppColors.sage,
      CareStat.mood => AppColors.honey,
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    Center(child: _PhotoBurst(photo: buddy.photo)),
                    const SizedBox(height: 20),
                    Text(
                      CareItem.fill(item.sentTitle, buddy.name),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item.sentSubtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: AppColors.stone,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          item.stat.name,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(child: _GrowingBar(value: value, color: color)),
                        const SizedBox(width: 16),
                        Text(
                          '$value%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOutCubic,
                      child: showSavePrompt
                          ? Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: _SavePrompt(
                                onSaveForever: onSaveForever,
                                onMaybeLater: onMaybeLater,
                              ),
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink),
                    onPressed: onSeeUpdates,
                    child: const Text('see care updates'),
                  ),
                  const SizedBox(height: 4),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                    onPressed: onBackToBuddies,
                    child: const Text(
                      'back to buddies',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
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

/// "keep your progress forever" card.
class _SavePrompt extends StatelessWidget {
  const _SavePrompt({this.onSaveForever, this.onMaybeLater});

  final VoidCallback? onSaveForever;
  final VoidCallback? onMaybeLater;

  @override
  Widget build(BuildContext context) {
    const buttonText = TextStyle(
      fontFamily: AppTheme.fontFamily,
      fontSize: 14,
      fontWeight: FontWeight.w700,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.sage,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.bookmark_border_rounded,
                  size: 20,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'keep your progress forever',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'save your buddies and care updates, so nothing gets lost '
            'if you change phones.',
            style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.stone),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.sage,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size.fromHeight(46),
                    textStyle: buttonText,
                  ),
                  onPressed: onSaveForever,
                  child: const Text('save forever'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.cream,
                    foregroundColor: AppColors.ink,
                    minimumSize: const Size.fromHeight(46),
                    textStyle: buttonText,
                  ),
                  onPressed: onMaybeLater,
                  child: const Text('maybe later'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Pale sage ring, the photo, a check badge and four confetti dots.
class _PhotoBurst extends StatelessWidget {
  const _PhotoBurst({required this.photo});

  final String photo;

  static const _ring = 190.0;
  static const _photo = 126.0;

  @override
  Widget build(BuildContext context) {
    Widget dot(double size, Color c) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        );

    return SizedBox(
      width: _ring + 20,
      height: _ring,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Container(
            width: _ring,
            height: _ring,
            decoration: BoxDecoration(
              color: AppColors.sage.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
          ),
          BuddyPhoto(path: photo, size: _photo, circle: true),
          Positioned(left: 22, top: 30, child: dot(10, AppColors.sage)),
          Positioned(left: 6, bottom: 40, child: dot(16, AppColors.terracotta)),
          Positioned(right: 18, bottom: 26, child: dot(12, AppColors.honey)),
          // "done" badge on the top-right of the ring.
          Positioned(
            right: 18,
            top: 18,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AppColors.terracotta,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded, size: 20, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fills from 0 to [value] once, for a little "it worked" moment.
class _GrowingBar extends StatelessWidget {
  const _GrowingBar({required this.value, required this.color});

  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: SizedBox(
        height: 10,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: AppColors.sand)),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value / 100),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (_, v, _) => FractionallySizedBox(
                widthFactor: v,
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
