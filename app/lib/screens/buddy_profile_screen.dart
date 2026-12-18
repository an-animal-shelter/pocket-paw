import 'package:material_ui/material_ui.dart';

import '../shared/mock/mock.dart';
import '../shared/models/buddy.dart';
import '../shared/models/care_item.dart';
import '../shared/models/care_rules.dart';
import '../shared/widgets/buddy_photo.dart';
import '../shared/widgets/care_icon.dart';
import '../shared/widgets/round_back_button.dart';
import '../shared/widgets/stat_bar.dart';
import '../shared/widgets/status_pill.dart';
import '../theme/app_theme.dart';

/// 03 buddy profile — photo, bars and "care for …" options.
class BuddyProfileScreen extends StatefulWidget {
  const BuddyProfileScreen({
    super.key,
    required this.buddy,
    this.onBack,
    this.onCareTap,
    this.onQaTap,
  });

  final Buddy buddy;
  final VoidCallback? onBack;

  /// Opens 04 care action once it exists.
  final ValueChanged<CareItem>? onCareTap;

  /// Opens the tester panel; the "qa" button is hidden when null.
  final VoidCallback? onQaTap;

  @override
  State<BuddyProfileScreen> createState() => _BuddyProfileScreenState();
}

class _BuddyProfileScreenState extends State<BuddyProfileScreen> {
  // TEMP: mock catalog until care items come from Supabase.
  final List<CareItem> _items = MockCareItems.all;
  late CareItem _selected;

  static const _photoHeight = 340.0;
  static const _sheetOverlap = 28.0;

  @override
  void initState() {
    super.initState();
    _selected = _suggestedItem();
  }

  @override
  void didUpdateWidget(BuddyProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Bars changed while the screen is open (QA panel): suggest again.
    if (CareRules.neediestStat(widget.buddy) !=
        CareRules.neediestStat(oldWidget.buddy)) {
      _selected = _suggestedItem();
    }
  }

  /// The item for the lowest bar (milo: hunger 35% → dinner).
  CareItem _suggestedItem() {
    final stat = CareRules.neediestStat(widget.buddy);
    return _items.firstWhere((i) => i.stat == stat, orElse: () => _items.first);
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.buddy;
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Stack(
              children: [
                BuddyPhoto(
                  path: b.photo,
                  width: double.infinity,
                  height: _photoHeight,
                  radius: 0,
                ),
                Container(
                  margin: const EdgeInsets.only(top: _photoHeight - _sheetOverlap),
                  padding: EdgeInsets.fromLTRB(
                    20, 24, 20, 24 + MediaQuery.paddingOf(context).bottom),
                  decoration: const BoxDecoration(
                    color: AppColors.cream,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: _Details(
                    buddy: b,
                    items: _items,
                    selected: _selected,
                    onCareTap: (item) {
                      setState(() => _selected = item);
                      widget.onCareTap?.call(item);
                    },
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: topInset + 8,
            left: 16,
            child: RoundBackButton(
              onTap: widget.onBack ?? () => Navigator.maybePop(context),
            ),
          ),
          if (widget.onQaTap != null)
            Positioned(
              top: topInset + 8,
              right: 16,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  minimumSize: const Size(56, 40),
                ),
                onPressed: widget.onQaTap,
                child: const Text('qa'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({
    required this.buddy,
    required this.items,
    required this.selected,
    required this.onCareTap,
  });

  final Buddy buddy;
  final List<CareItem> items;
  final CareItem selected;
  final ValueChanged<CareItem> onCareTap;

  @override
  Widget build(BuildContext context) {
    final b = buddy;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              b.name,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 10),
            StatusPill(b.status),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${b.ageLabel} · ${b.breed} · ${b.shelterName}',
          style: const TextStyle(fontSize: 13, color: AppColors.stone),
        ),
        const SizedBox(height: 10),
        Text(
          b.description,
          style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.ink),
        ),
        const SizedBox(height: 20),
        StatBar(label: 'hunger', value: b.hunger, color: AppColors.terracotta),
        const SizedBox(height: 12),
        StatBar(label: 'health', value: b.health, color: AppColors.sage),
        const SizedBox(height: 12),
        StatBar(label: 'mood', value: b.mood, color: AppColors.honey),
        const SizedBox(height: 24),
        Text(
          'care for ${b.name}',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            mainAxisExtent: 110,
          ),
          itemBuilder: (_, i) => _CareCard(
            item: items[i],
            selected: items[i].id == selected.id,
            onTap: () => onCareTap(items[i]),
          ),
        ),
      ],
    );
  }
}

class _CareCard extends StatelessWidget {
  const _CareCard({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final CareItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.white : AppColors.sand,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.terracotta : AppColors.sand,
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CareIcon(item),
                const Spacer(),
                Text(
                  item.priceLabel,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.effectLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, color: AppColors.stone),
            ),
          ],
        ),
      ),
    );
  }
}
