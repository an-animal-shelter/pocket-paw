import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/shared/net/server_ping.dart';
import 'package:pocket_paw/shared/state/startup_connection.dart';
import 'package:pocket_paw/shared/widgets/startup_gate.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  late bool online;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(ProviderScope(
      overrides: [
        pingServerProvider.overrideWithValue(() async {
          if (!online) throw const OfflineException();
        }),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: const StartupGate(child: Text('the app')),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('opens the app when online', (tester) async {
    online = true;
    await pump(tester);
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('07 offline: "try again" opens the app', (tester) async {
    online = false;
    await pump(tester);
    expect(find.text('no internet\nconnection'), findsOneWidget);
    expect(find.text('the app'), findsNothing);

    online = true;
    await tester.tap(find.text('try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('the app'), findsOneWidget);
  });

  testWidgets('07 offline: reconnects on its own', (tester) async {
    online = false;
    await pump(tester);

    online = true;
    await tester.pump(StartupConnectionNotifier.recheckEvery);
    await tester.pump();
    expect(find.text('the app'), findsOneWidget);
  });
}
