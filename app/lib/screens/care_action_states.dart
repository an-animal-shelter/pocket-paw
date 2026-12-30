part of 'care_action_screen.dart';

/// 4a — the form is read-only and the button is locked.
class _SendingView extends StatelessWidget {
  const _SendingView({
    required this.buddy,
    required this.item,
    required this.before,
    required this.color,
    required this.note,
    required this.onBack,
  });

  final Buddy buddy;
  final CareItem item;
  final int before;
  final Color color;
  final TextEditingController note;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final after = CareRules.applyToValue(before, item);
    return _StateLayout(
      onBack: onBack,
      footer: [
        const LockedButton(label: 'sending...'),
        const SizedBox(height: 12),
        const _Hint('button is locked, so a double tap can\'t send it twice.'),
      ],
      children: [
        Text(
          CareItem.fill(item.sendingTitle, buddy.name),
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.2,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 20),
        _ItemCard(item: item, buddyName: buddy.name),
        const SizedBox(height: 12),
        _StatCard(
          label: item.stat.name,
          value: '$before% → $after%',
          before: before,
          after: after,
          color: color,
        ),
        const SizedBox(height: 14),
        const Row(
          children: [
            Spinner(track: AppColors.sand),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'hang tight. please keep the app open while we send your care.',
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
        const SizedBox(height: 20),
        _SavedNote(controller: note, readOnly: true),
      ],
    );
  }
}

/// 4b — nothing was sent; the choice and the note are still here.
class _FailedView extends StatelessWidget {
  const _FailedView({
    required this.buddy,
    required this.item,
    required this.before,
    required this.color,
    required this.note,
    required this.onBack,
    required this.onRetry,
  });

  final Buddy buddy;
  final CareItem item;
  final int before;
  final Color color;
  final TextEditingController note;
  final VoidCallback onBack;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      onBack: onBack,
      footer: [
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 20),
          label: Text('try again · ${item.priceLabel}'),
        ),
        const SizedBox(height: 12),
        const _Hint('safe to retry. we check first, so you\'re never charged twice.'),
      ],
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.sand,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.terracotta, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.terracotta,
                  child: Icon(Icons.wifi_off_rounded,
                      size: 18, color: AppColors.ink),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'couldn\'t send your care',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'the connection dropped. no money was taken. '
                        '${buddy.name}\'s ${item.stat.name} is still $before% '
                        'and nothing was added to updates.',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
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
        const SizedBox(height: 12),
        _ItemCard(item: item, buddyName: buddy.name),
        const SizedBox(height: 12),
        _StatCard(
          label: item.stat.name,
          value: 'still $before%',
          before: before,
          after: before,
          color: color,
        ),
        const SizedBox(height: 20),
        _SavedNote(controller: note),
        const SizedBox(height: 10),
        const Text(
          'your choice and note are saved. you won\'t need to fill anything '
          'in again.',
          style: TextStyle(fontSize: 12, height: 1.4, color: AppColors.stone),
        ),
      ],
    );
  }
}

/// 4c — the order may have arrived, so nothing is sent again until we know.
class _CheckingView extends StatelessWidget {
  const _CheckingView({
    required this.buddy,
    required this.item,
    required this.onBack,
  });

  final Buddy buddy;
  final CareItem item;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      onBack: onBack,
      footer: [
        const LockedButton(label: 'checking...'),
        const SizedBox(height: 4),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.ink),
          onPressed: onBack,
          child: Text(
            'back to ${buddy.name}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
      ],
      children: [
        Center(
          child: Container(
            width: 110,
            height: 110,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.sand,
              shape: BoxShape.circle,
            ),
            child: const Spinner(size: 44),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'checking if your care went through',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.25,
            color: AppColors.ink,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'the connection dropped while sending. we\'re confirming before '
          'anything is sent again.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, height: 1.4, color: AppColors.stone),
        ),
        const SizedBox(height: 24),
        _ItemCard(item: item, buddyName: buddy.name),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.sand,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              _Outcome(
                icon: Icons.check_rounded,
                color: AppColors.sage,
                text: 'if it went through, we\'ll show it in updates. '
                    'no second charge.',
              ),
              SizedBox(height: 12),
              _Outcome(
                icon: Icons.refresh_rounded,
                color: AppColors.honey,
                text: 'if it didn\'t, you can try again. '
                    'your choice and note are saved.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Back button, scrolling content and a footer fixed at the bottom.
class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.onBack,
    required this.children,
    required this.footer,
  });

  final VoidCallback onBack;
  final List<Widget> children;
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: RoundBackButton(onTap: onBack),
                    ),
                    const SizedBox(height: 20),
                    ...children,
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(children: footer),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.before,
    required this.after,
    required this.color,
  });

  final String label;
  final String value;
  final int before;
  final int after;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w700,
      color: AppColors.ink,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.sand,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(label, style: textStyle),
              const Spacer(),
              Text(value, style: textStyle),
            ],
          ),
          const SizedBox(height: 10),
          _BeforeAfterBar(
            before: before,
            after: after,
            color: color,
            track: AppColors.cream,
          ),
        ],
      ),
    );
  }
}

class _SavedNote extends StatelessWidget {
  const _SavedNote({required this.controller, this.readOnly = false});

  final TextEditingController controller;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    const hint = TextStyle(fontSize: 12, color: AppColors.stone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('note for the shelter team (optional)', style: hint),
        const SizedBox(height: 8),
        _NoteField(
          controller: controller,
          readOnly: readOnly,
          fill: AppColors.sand,
          minLines: 2,
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const Text('up to $_noteLimit characters', style: hint),
            const Spacer(),
            Text('${controller.text.length} / $_noteLimit', style: hint),
          ],
        ),
      ],
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: color,
          child: Icon(icon, size: 14, color: AppColors.ink),
        ),
        const SizedBox(width: 12),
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
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12, height: 1.4, color: AppColors.stone),
    );
  }
}
