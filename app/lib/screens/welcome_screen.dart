import 'package:material_ui/material_ui.dart';

import '../shared/mock/mock.dart';
import '../theme/app_theme.dart';

/// 01 welcome — first screen the user sees.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, this.onMeetBuddy});

  /// Called by "meet your buddy". Wired up once the buddies list exists.
  final VoidCallback? onMeetBuddy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              const Center(child: _BuddyHero()),
              const Spacer(flex: 3),
              const Text(
                'pocket paw',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'small acts of care for real shelter pets.\n'
                'feed, heal, and get photo updates\n'
                'straight from their bowl.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: AppColors.stone,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'your shelter buddy, always with you.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const Spacer(flex: 4),
              FilledButton(
                onPressed: onMeetBuddy ?? () {},
                child: const Text('meet your buddy'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sand ring with the buddy photo, a name pill and a "+40%" care badge.
class _BuddyHero extends StatelessWidget {
  const _BuddyHero();

  static const _ring = 250.0;
  static const _photo = 176.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _ring,
      height: _ring,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Container(
            width: _ring,
            height: _ring,
            decoration: const BoxDecoration(
              color: AppColors.sand,
              shape: BoxShape.circle,
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: _photo,
              height: _photo,
              child: Image.asset(
                MockBuddies.milo.photo,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.cream,
                  child: Icon(Icons.pets_rounded,
                      size: 64, color: AppColors.stone),
                ),
              ),
            ),
          ),
          // "milo" name pill, overlapping the ring on the left.
          Positioned(
            left: -6,
            top: 76,
            child: _Pill(
              color: AppColors.sage,
              child: Text(
                MockBuddies.milo.name,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.white,
                ),
              ),
            ),
          ),
          // "+40%" care badge at the bottom right.
          Positioned(
            right: -4,
            bottom: 50,
            child: _Pill(
              color: AppColors.white,
              shadow: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.pets_rounded,
                      size: 16, color: AppColors.terracotta),
                  const SizedBox(width: 6),
                  Text(
                    '+${MockCareItems.dinner.boost}%',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.terracotta,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.child, this.shadow = false});

  final Color color;
  final Widget child;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(100),
        boxShadow: shadow
            ? const [
                BoxShadow(
                  color: Color(0x142D2926),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
