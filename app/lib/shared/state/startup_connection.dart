import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/server_ping.dart';

enum StartupStatus {
  /// First check after launch.
  opening,
  offline,

  /// Offline, and the user tapped "try again".
  retrying,
  online,
}

/// Whether the app could reach the server when it was opened.
/// Stays [StartupStatus.online] afterwards: a later drop must not hide the
/// screen the user is on.
class StartupConnectionNotifier extends Notifier<StartupStatus> {
  static const recheckEvery = Duration(seconds: 5);

  Timer? _timer;
  bool _checking = false;

  @override
  StartupStatus build() {
    ref.onDispose(() => _timer?.cancel());
    scheduleMicrotask(_check);
    return StartupStatus.opening;
  }

  void retry() {
    if (state != StartupStatus.offline) return;
    state = StartupStatus.retrying;
    _check();
  }

  Future<void> _check() async {
    // An automatic check may already be running; it will update the state.
    if (_checking || !ref.mounted) return;
    _checking = true;
    _timer?.cancel();

    var online = true;
    try {
      await ref.read(pingServerProvider)();
    } on OfflineException {
      online = false;
    } finally {
      _checking = false;
    }

    if (!ref.mounted) return;
    state = online ? StartupStatus.online : StartupStatus.offline;
    if (!online) _timer = Timer(recheckEvery, _check);
  }
}

final startupConnectionProvider =
    NotifierProvider<StartupConnectionNotifier, StartupStatus>(
  StartupConnectionNotifier.new,
);
