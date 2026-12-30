import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/care_item.dart';
import '../net/care_api.dart';
import '../net/server_ping.dart';
import '../qa/qa_network.dart';
import 'care_store.dart';

enum CarePhase {
  /// 04, the form.
  idle,

  /// 4a, waiting for the server.
  sending,

  /// 4c, the connection dropped and we don't know if the order arrived.
  checking,

  /// 4b, the order is known not to have arrived.
  failed,

  /// 05 opens; kept until the form is opened again.
  sent,
}

class CareSendState {
  const CareSendState({
    this.phase = CarePhase.idle,
    this.note = '',
    this.orderId,
  });

  final CarePhase phase;

  /// Kept so the user never has to type it twice.
  final String note;

  /// Set by the first attempt and reused by every retry.
  final String? orderId;

  /// A second tap must not send anything.
  bool get isLocked => switch (phase) {
        CarePhase.sending || CarePhase.checking || CarePhase.sent => true,
        CarePhase.idle || CarePhase.failed => false,
      };
}

typedef CareTarget = ({String buddyId, CareItem item});

/// Sends one care item to one buddy. Lives outside the screen, so the state
/// and the note survive leaving it.
///
/// Bars and updates change only after the order is confirmed.
class CareSendNotifier extends Notifier<CareSendState> {
  CareSendNotifier(this.target);

  final CareTarget target;

  static const recheckEvery = Duration(seconds: 3);

  @override
  CareSendState build() => const CareSendState();

  /// Call before showing the form: starts over if the last order was sent.
  void open() {
    if (state.phase == CarePhase.sent) state = const CareSendState();
  }

  Future<void> send(String note) async {
    if (state.isLocked) return;
    final orderId = state.orderId ?? _newOrderId();
    void show(CarePhase phase) =>
        state = CareSendState(phase: phase, note: note, orderId: orderId);

    show(CarePhase.sending);
    final api = ref.read(careApiProvider);

    // Check first: a retried order may have arrived after all.
    // If this fails, nothing was sent.
    try {
      final received = await api.wasReceived(orderId);
      if (!ref.mounted) return;
      if (received) {
        _complete(orderId, note);
        return;
      }
    } on OfflineException {
      if (ref.mounted) show(CarePhase.failed);
      return;
    }

    try {
      await api.submit(
        orderId: orderId,
        buddyId: target.buddyId,
        itemId: target.item.id,
        note: note,
      );
      if (ref.mounted) _complete(orderId, note);
      return;
    } on OfflineException {
      if (!ref.mounted) return;
      show(CarePhase.checking);
    }

    // The order may have arrived: keep asking until the server answers.
    while (ref.mounted) {
      try {
        final received = await api.wasReceived(orderId);
        if (!ref.mounted) return;
        if (received) {
          _complete(orderId, note);
        } else {
          show(CarePhase.failed);
        }
        return;
      } on OfflineException {
        await Future<void>.delayed(recheckEvery);
      }
    }
  }

  void _complete(String orderId, String note) {
    ref.read(buddiesProvider.notifier).sendCare(
          target.buddyId,
          target.item,
          note: note,
          orderId: orderId,
        );
    state = const CareSendState(phase: CarePhase.sent);
  }
}

final careSendProvider =
    NotifierProvider.family<CareSendNotifier, CareSendState, CareTarget>(
  CareSendNotifier.new,
);

final careApiProvider = Provider<CareApi>(
  (ref) => QaCareApi(LocalCareApi(ref.watch(pingServerProvider)), ref),
);

/// Random UUID v4, ready to be a Postgres `uuid` key.
String _newOrderId() {
  final random = Random.secure();
  final bytes = List.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 0x0f) | 0x40;
  bytes[8] = (bytes[8] & 0x3f) | 0x80;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
      '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}
