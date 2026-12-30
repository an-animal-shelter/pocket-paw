import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../screens/offline_screen.dart';
import '../state/startup_connection.dart';
import 'spinner.dart';

/// Shows the app once the server was reached, and 07 offline until then.
class StartupGate extends ConsumerWidget {
  const StartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(startupConnectionProvider);
    return switch (status) {
      StartupStatus.opening =>
        const Scaffold(body: Center(child: Spinner(size: 32))),
      StartupStatus.offline || StartupStatus.retrying => OfflineScreen(
          retrying: status == StartupStatus.retrying,
          onRetry: ref.read(startupConnectionProvider.notifier).retry,
        ),
      StartupStatus.online => child,
    };
  }
}
