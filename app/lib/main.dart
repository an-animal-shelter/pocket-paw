import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'router.dart';
import 'shared/widgets/startup_gate.dart';
import 'theme/app_theme.dart';

// Keys come from supabase.json at launch:
// flutter run --dart-define-from-file=supabase.json
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  assert(supabaseUrl.isNotEmpty, 'Run with --dart-define-from-file=supabase.json');
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);
  // Not awaited: without internet it would keep the app on the launch screen.
  unawaited(_logShelters());
  runApp(const ProviderScope(child: MyApp()));
}

/// TEMP: connection check — remove once the first real screen reads data.
Future<void> _logShelters() async {
  try {
    final rows = await Supabase.instance.client.from('shelters').select('name, city');
    debugPrint('Supabase OK: $rows');
  } catch (e) {
    debugPrint('Supabase ERROR: $e');
  }
}

final supabase = Supabase.instance.client;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pocket Paw',
      debugShowCheckedModeBanner: false,
      // The design is light-only for now.
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (_, child) => StartupGate(child: child!),
    );
  }
}
