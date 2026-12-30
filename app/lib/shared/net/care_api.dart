import 'server_ping.dart';

/// Where care orders go. Both methods throw [OfflineException] when the
/// server can't be reached.
///
/// [orderId] is made on the phone and stays the same for every retry, so the
/// server can recognise an order it already has.
abstract interface class CareApi {
  /// Must accept each [orderId] only once: sending it again changes nothing.
  /// After an [OfflineException] the order may or may not have arrived.
  Future<void> submit({
    required String orderId,
    required String buddyId,
    required String itemId,
    required String note,
  });

  Future<bool> wasReceived(String orderId);
}

/// TEMP: there is no orders table yet, so orders are kept in memory. The
/// server is still contacted, so losing the internet fails like it will later.
/// TODO(orders): replace with Supabase, with the order id as a unique key.
class LocalCareApi implements CareApi {
  LocalCareApi(this._ping);

  final PingServer _ping;
  final _received = <String>{};

  @override
  Future<void> submit({
    required String orderId,
    required String buddyId,
    required String itemId,
    required String note,
  }) async {
    await _ping();
    _received.add(orderId);
  }

  @override
  Future<bool> wasReceived(String orderId) async {
    await _ping();
    return _received.contains(orderId);
  }
}
