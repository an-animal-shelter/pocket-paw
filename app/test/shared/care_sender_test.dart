import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:pocket_paw/shared/mock/mock.dart';
import 'package:pocket_paw/shared/net/care_api.dart';
import 'package:pocket_paw/shared/net/server_ping.dart';
import 'package:pocket_paw/shared/qa/qa_network.dart';
import 'package:pocket_paw/shared/state/care_sender.dart';
import 'package:pocket_paw/shared/state/care_store.dart';

class _FakeCareApi implements CareApi {
  bool online = true;

  /// Runs instead of a normal submit, then is cleared.
  void Function(String orderId)? onNextSubmit;

  final received = <String>[];
  final submitted = <String>[];

  void _connect() {
    if (!online) throw const OfflineException();
  }

  @override
  Future<void> submit({
    required String orderId,
    required String buddyId,
    required String itemId,
    required String note,
  }) async {
    _connect();
    submitted.add(orderId);
    final custom = onNextSubmit;
    onNextSubmit = null;
    custom == null ? received.add(orderId) : custom(orderId);
  }

  @override
  Future<bool> wasReceived(String orderId) async {
    _connect();
    return received.contains(orderId);
  }
}

void main() {
  final dinner = careSendProvider(
    (buddyId: 'milo', item: MockCareItems.dinner),
  );

  (ProviderContainer, _FakeCareApi) setUpSender() {
    final api = _FakeCareApi();
    final container = ProviderContainer(
      overrides: [careApiProvider.overrideWithValue(api)],
    );
    addTearDown(container.dispose);
    return (container, api);
  }

  void expectNothingChanged(ProviderContainer c) {
    expect(c.read(buddyProvider('milo')).hunger, 35);
    expect(c.read(sentCareProvider), isEmpty);
  }

  test('confirmed care changes the bar and updates once', () async {
    final (c, api) = setUpSender();

    final first = c.read(dinner.notifier).send('blue bowl');
    final doubleTap = c.read(dinner.notifier).send('blue bowl');
    expect(c.read(dinner).phase, CarePhase.sending);
    expectNothingChanged(c);
    await Future.wait([first, doubleTap]);

    expect(c.read(dinner).phase, CarePhase.sent);
    expect(api.submitted, hasLength(1));
    expect(c.read(buddyProvider('milo')).hunger, 75);
    expect(c.read(sentCareProvider).single.note, 'blue bowl');
  });

  test('no internet: nothing changes, the note is kept, retry works', () async {
    final (c, api) = setUpSender();
    api.online = false;
    await c.read(dinner.notifier).send('blue bowl');

    expect(c.read(dinner).phase, CarePhase.failed);
    expect(c.read(dinner).note, 'blue bowl');
    expect(api.submitted, isEmpty);
    expectNothingChanged(c);

    api.online = true;
    await c.read(dinner.notifier).send(c.read(dinner).note);
    expect(c.read(dinner).phase, CarePhase.sent);
    expect(c.read(sentCareProvider), hasLength(1));
  });

  test('dropped, but the order arrived: counted once', () async {
    final (c, api) = setUpSender();
    api.onNextSubmit = (id) {
      api.received.add(id);
      throw const OfflineException();
    };
    await c.read(dinner.notifier).send('');

    expect(c.read(dinner).phase, CarePhase.sent);
    expect(api.submitted, hasLength(1));
    expect(c.read(buddyProvider('milo')).hunger, 75);
    expect(c.read(sentCareProvider), hasLength(1));
  });

  test('order that arrives late is found by the retry, not sent again',
      () async {
    final (c, api) = setUpSender();
    api.onNextSubmit = (_) => throw const OfflineException();
    await c.read(dinner.notifier).send('');
    expect(c.read(dinner).phase, CarePhase.failed);
    expectNothingChanged(c);

    api.received.add(api.submitted.single);
    await c.read(dinner.notifier).send('');
    expect(c.read(dinner).phase, CarePhase.sent);
    expect(api.submitted, hasLength(1));
    expect(c.read(sentCareProvider), hasLength(1));
  });

  testWidgets('keeps checking until the server answers', (tester) async {
    final (c, api) = setUpSender();
    api.onNextSubmit = (_) {
      api.online = false;
      throw const OfflineException();
    };
    c.read(dinner.notifier).send('');
    await tester.pump();
    expect(c.read(dinner).phase, CarePhase.checking);

    await tester.pump(CareSendNotifier.recheckEvery);
    expect(c.read(dinner).phase, CarePhase.checking);
    expectNothingChanged(c);

    api.online = true;
    await tester.pump(CareSendNotifier.recheckEvery);
    await tester.pump();
    expect(c.read(dinner).phase, CarePhase.failed);
  });

  testWidgets('qa: "drops, but sent" goes through checking once',
      (tester) async {
    final c = ProviderContainer(
      overrides: [pingServerProvider.overrideWithValue(() async {})],
    );
    addTearDown(c.dispose);
    c.read(qaNetworkProvider.notifier).set(QaNetwork.dropSent);

    c.read(dinner.notifier).send('');
    await tester.pump();
    expect(c.read(dinner).phase, CarePhase.sending);
    await tester.pump(QaCareApi.delay);
    await tester.pump();
    expect(c.read(dinner).phase, CarePhase.checking);
    await tester.pump(QaCareApi.delay);
    await tester.pump();
    expect(c.read(dinner).phase, CarePhase.sent);
    expect(c.read(sentCareProvider), hasLength(1));
    expect(c.read(qaNetworkProvider), QaNetwork.normal);
  });
}
