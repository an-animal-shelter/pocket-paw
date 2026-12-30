import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../net/care_api.dart';
import '../net/server_ping.dart';

/// What happens to the next care order. Lets testers see states that are hard
/// to catch by hand, like the internet dropping in the middle of sending.
enum QaNetwork {
  normal('normal'),
  slow('slow'),
  dropNotSent('drops, not sent'),
  dropSent('drops, but sent');

  const QaNetwork(this.label);
  final String label;
}

/// Applies to one order, then goes back to [QaNetwork.normal].
class QaNetworkNotifier extends Notifier<QaNetwork> {
  @override
  QaNetwork build() => QaNetwork.normal;

  void set(QaNetwork value) => state = value;
}

final qaNetworkProvider =
    NotifierProvider<QaNetworkNotifier, QaNetwork>(QaNetworkNotifier.new);

/// Passes everything through unless a tester picked a [QaNetwork].
class QaCareApi implements CareApi {
  QaCareApi(this._api, this._ref);

  final CareApi _api;
  final Ref _ref;

  static const delay = Duration(seconds: 3);
  bool _slowCheck = false;

  @override
  Future<void> submit({
    required String orderId,
    required String buddyId,
    required String itemId,
    required String note,
  }) async {
    final network = _ref.read(qaNetworkProvider);
    if (network != QaNetwork.normal) {
      _ref.read(qaNetworkProvider.notifier).set(QaNetwork.normal);
      await Future<void>.delayed(delay);
    }
    if (network != QaNetwork.dropNotSent) {
      await _api.submit(
        orderId: orderId,
        buddyId: buddyId,
        itemId: itemId,
        note: note,
      );
    }
    if (network == QaNetwork.dropNotSent || network == QaNetwork.dropSent) {
      _slowCheck = true;
      throw const OfflineException();
    }
  }

  @override
  Future<bool> wasReceived(String orderId) async {
    if (_slowCheck) {
      _slowCheck = false;
      await Future<void>.delayed(delay);
    }
    return _api.wasReceived(orderId);
  }
}
