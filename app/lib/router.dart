import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/buddies_screen.dart';
import 'screens/buddy_profile_screen.dart';
import 'screens/care_action_screen.dart';
import 'screens/care_sent_screen.dart';
import 'screens/updates_screen.dart';
import 'screens/welcome_screen.dart';
import 'shared/mock/mock.dart';
import 'shared/models/care_item.dart';
import 'shared/qa/qa_stats_sheet.dart';
import 'shared/state/care_sender.dart';
import 'shared/state/care_store.dart';
import 'shared/widgets/pocket_nav_bar.dart';

abstract final class Routes {
  static const welcome = '/';
  static const buddies = '/buddies';
  static const updates = '/updates';

  /// 03, full-screen without the tab bar.
  static String buddy(String id) => '/buddy/$id';

  /// 04
  static String care(String buddyId, String itemId) =>
      '/buddy/$buddyId/care/$itemId';

  /// 05 — replaces the stack so "back" can't resend.
  static String sent(String buddyId, String itemId) =>
      '/sent/$buddyId/$itemId';
}

// TEMP: catalog lookup from mock until care items come from Supabase.
CareItem _item(String id) => MockCareItems.all.firstWhere((i) => i.id == id);

final router = GoRouter(
  initialLocation: Routes.welcome,
  routes: [
    GoRoute(
      path: Routes.welcome,
      builder: (context, _) =>
          WelcomeScreen(onMeetBuddy: () => context.go(Routes.buddies)),
    ),
    GoRoute(
      path: '/buddy/:id',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        return Consumer(
          builder: (context, ref, _) => BuddyProfileScreen(
            buddy: ref.watch(buddyProvider(id)),
            onBack: () => context.pop(),
            onCareTap: (item) {
              ref.read(careSendProvider((buddyId: id, item: item)).notifier)
                  .open();
              context.push(Routes.care(id, item.id));
            },
            onQaTap:
                qaToolsEnabled ? () => showQaStatsSheet(context, id) : null,
          ),
        );
      },
      routes: [
        GoRoute(
          path: 'care/:itemId',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            final item = _item(state.pathParameters['itemId']!);
            final send = careSendProvider((buddyId: id, item: item));
            return Consumer(
              builder: (context, ref, _) {
                // 05 opens only after the order is confirmed.
                ref.listen(send, (_, next) {
                  if (next.phase == CarePhase.sent) {
                    context.go(Routes.sent(id, item.id));
                  }
                });
                return CareActionScreen(
                  buddy: ref.watch(buddyProvider(id)),
                  item: item,
                  send: ref.watch(send),
                  onBack: () => context.pop(),
                  onSend: ref.read(send.notifier).send,
                );
              },
            );
          },
        ),
      ],
    ),
    GoRoute(
      path: '/sent/:id/:itemId',
      builder: (context, state) {
        final id = state.pathParameters['id']!;
        final item = _item(state.pathParameters['itemId']!);
        return Consumer(
          builder: (context, ref, _) => CareSentScreen(
            buddy: ref.watch(buddyProvider(id)),
            item: item,
            onSeeUpdates: () => context.go(Routes.updates),
            onBackToBuddies: () => context.go(Routes.buddies),
            showSavePrompt: ref.watch(savePromptProvider),
            onMaybeLater: () => ref.read(savePromptProvider.notifier).dismiss(),
            // TODO(auth): sign in / link account via Supabase, then dismiss.
            onSaveForever: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('saving is coming soon. your care is already counted.'),
              ),
            ),
          ),
        );
      },
    ),
    // Tabs with the floating "buddies / updates" bar.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: PocketNavBar(
          currentIndex: shell.currentIndex,
          onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
        ),
      ),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.buddies,
            builder: (context, _) => Consumer(
              builder: (context, ref, _) => BuddiesScreen(
                buddies: ref.watch(buddiesProvider),
                onBuddyTap: (b) => context.push(Routes.buddy(b.id)),
              ),
            ),
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: Routes.updates,
            builder: (context, _) => Consumer(
              builder: (context, ref, _) => UpdatesScreen(
                // TEMP: shelter reports from mock until the admin panel.
                updates: MockUpdates.all,
                pending: ref.watch(sentCareProvider),
                buddies: ref.watch(buddiesProvider),
              ),
            ),
          ),
        ]),
      ],
    ),
  ],
);
