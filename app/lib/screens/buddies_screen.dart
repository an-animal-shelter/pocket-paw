import 'package:material_ui/material_ui.dart';

import '../shared/models/buddy.dart';
import '../shared/widgets/buddy_photo.dart';
import '../shared/widgets/status_pill.dart';
import '../theme/app_theme.dart';

enum BuddyFilter {
  all('all'),
  dogs('dogs'),
  cats('cats'),
  urgent('urgent care');

  const BuddyFilter(this.label);
  final String label;

  bool matches(Buddy b) => switch (this) {
        BuddyFilter.all => true,
        BuddyFilter.dogs => b.species == Species.dog,
        BuddyFilter.cats => b.species == Species.cat,
        BuddyFilter.urgent => b.needsUrgentCare,
      };
}

/// 02 choose buddy — "who needs a friend today?"
class BuddiesScreen extends StatefulWidget {
  const BuddiesScreen({super.key, required this.buddies, this.onBuddyTap});

  final List<Buddy> buddies;

  /// Opens the buddy profile (03) once it exists.
  final ValueChanged<Buddy>? onBuddyTap;

  @override
  State<BuddiesScreen> createState() => _BuddiesScreenState();
}

class _BuddiesScreenState extends State<BuddiesScreen> {
  BuddyFilter _filter = BuddyFilter.all;

  @override
  Widget build(BuildContext context) {
    final visible = widget.buddies.where(_filter.matches).toList();
    final urgentCount = widget.buddies.where(BuddyFilter.urgent.matches).length;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 24, 20, 20),
            sliver: SliverToBoxAdapter(
              child: Text(
                'who needs a friend\ntoday?',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (final f in BuddyFilter.values) ...[
                    _FilterChip(
                      label: f.label,
                      selected: f == _filter,
                      count: f == BuddyFilter.urgent ? urgentCount : null,
                      onTap: () => setState(() => _filter = f),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          if (visible.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text(
                  'everyone is fed and happy for now.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.stone),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _BuddyCard(
                buddy: visible[i],
                onTap: () => widget.onBuddyTap?.call(visible[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.fromLTRB(16, 8, count != null ? 6 : 16, 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.white,
          borderRadius: BorderRadius.circular(100),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.sand,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.white : AppColors.ink,
              ),
            ),
            if (count != null) ...[
              const SizedBox(width: 6),
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.terracotta,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BuddyCard extends StatelessWidget {
  const _BuddyCard({required this.buddy, required this.onTap});

  final Buddy buddy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.sand,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              BuddyPhoto(path: buddy.photo, size: 80),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          buddy.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${buddy.ageLabel} · ${buddy.species.label}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.stone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    StatusPill(buddy.status),
                    const SizedBox(height: 8),
                    Text(
                      buddy.shelterName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.stone,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
