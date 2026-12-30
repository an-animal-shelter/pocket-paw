import 'package:material_ui/material_ui.dart';

import '../shared/mock/mock.dart';
import '../shared/widgets/buddy_photo.dart';
import '../shared/widgets/spinner.dart';
import '../theme/app_theme.dart';

/// 07 offline — the app was opened without internet.
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({
    super.key,
    required this.onRetry,
    this.retrying = false,
  });

  final VoidCallback onRetry;
  final bool retrying;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.pets_rounded,
                            size: 18, color: AppColors.terracotta),
                        SizedBox(width: 8),
                        Text(
                          'pocket paw',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    const Center(child: _OfflineHero()),
                    const SizedBox(height: 32),
                    const Text(
                      'no internet\nconnection',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'we can\'t load your buddies right now. '
                      'check wi-fi or mobile data and try again.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: AppColors.stone,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.sand,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Row(
                        children: [
                          CircleAvatar(
                            radius: 11,
                            backgroundColor: AppColors.sage,
                            child: Icon(Icons.check_rounded,
                                size: 14, color: AppColors.ink),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'nothing is lost. your saved choices stay '
                              'on this phone.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                height: 1.4,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                children: [
                  if (retrying)
                    const LockedButton(label: 'checking...')
                  else
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: const Text('try again'),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'we\'ll also reconnect on our own when you\'re back online.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.stone),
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

class _OfflineHero extends StatelessWidget {
  const _OfflineHero();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const SizedBox.expand(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.sand,
                shape: BoxShape.circle,
              ),
            ),
          ),
          BuddyPhoto(path: MockBuddies.milo.photo, size: 136, circle: true),
          Positioned(
            right: 0,
            top: 14,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.terracotta,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.wifi_off_rounded,
                  size: 22, color: AppColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}
