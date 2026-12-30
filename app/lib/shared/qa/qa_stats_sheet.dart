import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../models/care_item.dart';
import '../models/care_rules.dart';
import '../state/care_store.dart';
import 'qa_network.dart';

/// Tester-only tools. On in debug; in release builds only with
/// `--dart-define=QA_TOOLS=true`. Never pass it for a store release.
const qaToolsEnabled =
    bool.fromEnvironment('QA_TOOLS', defaultValue: kDebugMode);

/// Boundary values from the test plan.
const qaPresets = <CareStat, List<int>>{
  CareStat.hunger: [59, 60, 61],
  CareStat.health: [49, 50, 51, 69, 70, 71],
  CareStat.mood: [49, 50, 51],
};

Future<void> showQaStatsSheet(BuildContext context, String buddyId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.cream,
      builder: (_) => QaStatsSheet(buddyId: buddyId),
    );

/// Sets a buddy's bars to any value, in memory until the app restarts, and
/// breaks the internet for the next care on purpose.
class QaStatsSheet extends ConsumerWidget {
  const QaStatsSheet({super.key, required this.buddyId});

  final String buddyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buddy = ref.watch(buddyProvider(buddyId));
    final notifier = ref.read(buddiesProvider.notifier);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'qa · ${buddy.name}\'s bars',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            for (final stat in CareStat.values)
              _StatEditor(
                stat: stat,
                value: CareRules.currentValue(buddy, stat),
                onChanged: (v) => notifier.setStat(buddyId, stat, v),
              ),
            TextButton(
              key: const ValueKey('qa-reset'),
              onPressed: () => notifier.resetStats(buddyId),
              child: const Text('reset to original'),
            ),
            const SizedBox(height: 12),
            const Text(
              'internet for the next care',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final network in QaNetwork.values)
                  _PresetChip(
                    key: ValueKey('qa-network-${network.name}'),
                    label: network.label,
                    selected: network == ref.watch(qaNetworkProvider),
                    onTap: () =>
                        ref.read(qaNetworkProvider.notifier).set(network),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatEditor extends StatelessWidget {
  const _StatEditor({
    required this.stat,
    required this.value,
    required this.onChanged,
  });

  final CareStat stat;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(stat.name, style: textStyle),
              const Spacer(),
              IconButton(
                key: ValueKey('qa-${stat.name}-minus'),
                onPressed: value > 0 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              SizedBox(
                width: 48,
                child: Text(
                  '$value%',
                  textAlign: TextAlign.center,
                  style: textStyle,
                ),
              ),
              IconButton(
                key: ValueKey('qa-${stat.name}-plus'),
                onPressed:
                    value < CareRules.max ? () => onChanged(value + 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in qaPresets[stat]!)
                _PresetChip(
                  key: ValueKey('qa-${stat.name}-$preset'),
                  label: '$preset',
                  selected: preset == value,
                  onTap: () => onChanged(preset),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.sand,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.white : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
