import 'package:material_ui/material_ui.dart';

import '../shared/models/buddy.dart';
import '../shared/models/care_item.dart';
import '../shared/models/care_rules.dart';
import '../shared/widgets/care_icon.dart';
import '../shared/widgets/round_back_button.dart';
import '../theme/app_theme.dart';

/// 04 care action — "send dinner to milo".
class CareActionScreen extends StatefulWidget {
  const CareActionScreen({
    super.key,
    required this.buddy,
    required this.item,
    required this.onSend,
    this.onBack,
  });

  final Buddy buddy;
  final CareItem item;

  /// Called with the optional note.
  final ValueChanged<String> onSend;
  final VoidCallback? onBack;

  @override
  State<CareActionScreen> createState() => _CareActionScreenState();
}

class _CareActionScreenState extends State<CareActionScreen> {
  static const _noteLimit = 500;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    _note.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.buddy;
    final item = widget.item;
    final before = CareRules.currentValue(b, item.stat);
    final after = CareRules.applyToValue(before, item);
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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RoundBackButton(
                      onTap: widget.onBack ?? () => Navigator.maybePop(context),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      CareItem.fill(item.actionTitle, b.name),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _ItemCard(item: item),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text(
                          '${item.stat.name} after care',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$before% to $after%',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _BeforeAfterBar(before: before, after: after, color: color),
                    const SizedBox(height: 24),
                    _InfoBox(
                      text: '100% goes straight to ${b.shelterName} for '
                          '${CareItem.fill(item.purpose, b.name)}.',
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Text(
                          'note (optional)',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${_note.text.length} / $_noteLimit',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.stone,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _note,
                      maxLength: _noteLimit,
                      minLines: 4,
                      maxLines: 6,
                      textCapitalization: TextCapitalization.none,
                      style: const TextStyle(fontSize: 14, color: AppColors.ink),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'leave a tiny note for the shelter team...',
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: AppColors.stone,
                        ),
                        filled: true,
                        fillColor: AppColors.white,
                        contentPadding: const EdgeInsets.all(14),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.sand,
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: AppColors.terracotta,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: () => widget.onSend(_note.text),
                child: Text('send care · ${item.priceLabel}'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item});

  final CareItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CareIcon(item, size: 60, radius: 14),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.effectLabel,
                  style: const TextStyle(fontSize: 12, color: AppColors.stone),
                ),
              ],
            ),
          ),
          Text(
            item.priceLabel,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

/// Track → light fill up to [after] → solid fill up to [before].
class _BeforeAfterBar extends StatelessWidget {
  const _BeforeAfterBar({
    required this.before,
    required this.after,
    required this.color,
  });

  final int before;
  final int after;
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
            FractionallySizedBox(
              widthFactor: after / 100,
              child: ColoredBox(color: color.withValues(alpha: 0.4)),
            ),
            FractionallySizedBox(
              widthFactor: before / 100,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: ColoredBox(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBox extends StatelessWidget {
  const _InfoBox({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sage.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.pets_rounded, size: 18, color: AppColors.sage),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                height: 1.4,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
