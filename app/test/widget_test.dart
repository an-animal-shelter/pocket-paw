import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pocket_paw/screens/welcome_screen.dart';
import 'package:pocket_paw/theme/app_theme.dart';

void main() {
  testWidgets('Welcome screen matches the design copy', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
    );

    expect(find.text('pocket paw'), findsOneWidget);
    expect(find.text('milo'), findsOneWidget);
    expect(find.text('+40%'), findsOneWidget);
    expect(find.text('meet your buddy'), findsOneWidget);
  });
}
