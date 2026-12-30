import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

const _supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const _pingTimeout = Duration(seconds: 8);

/// Our server can't be reached: no internet, or the connection dropped.
class OfflineException implements Exception {
  const OfflineException();
}

/// Completes when the server answers, throws [OfflineException] otherwise.
typedef PingServer = Future<void> Function();

/// Asks our own server instead of the system "is wi-fi on" flag, because
/// wi-fi can be connected and still have no internet.
/// Any HTTP answer counts, even an error status.
Future<void> pingSupabase() async {
  final client = HttpClient();

  Future<void> ask() async {
    final request =
        await client.getUrl(Uri.parse('$_supabaseUrl/auth/v1/health'));
    final response = await request.close();
    await response.drain<void>();
  }

  try {
    await ask().timeout(_pingTimeout);
  } on IOException {
    throw const OfflineException();
  } on TimeoutException {
    throw const OfflineException();
  } finally {
    client.close(force: true);
  }
}

final pingServerProvider = Provider<PingServer>((_) => pingSupabase);
