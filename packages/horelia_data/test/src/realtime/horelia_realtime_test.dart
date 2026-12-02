import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_data/horelia_data.dart';

/// A fake channel: records what the helper opens and lets the test push
/// messages and link states.
final class FakeTransport implements RealtimeTransport {
  final List<FakeLink> links = [];
  final List<String> tokensHandedOver = [];
  final StreamController<String> tokens = StreamController<String>.broadcast();

  FakeLink get last => links.last;

  @override
  RealtimeLink open(
    String topic, {
    required void Function() onMessage,
    required void Function(RealtimeLinkStatus status) onStatus,
  }) {
    final link = FakeLink(topic, onMessage, onStatus);
    links.add(link);
    return link;
  }

  @override
  Stream<String> get accessTokenRefreshes => tokens.stream;

  @override
  Future<void> updateAccessToken(String token) async {
    tokensHandedOver.add(token);
  }
}

final class FakeLink implements RealtimeLink {
  FakeLink(this.topic, this._onMessage, this._onStatus);

  final String topic;
  final void Function() _onMessage;
  final void Function(RealtimeLinkStatus status) _onStatus;
  bool closed = false;

  void message() => _onMessage();

  void status(RealtimeLinkStatus status) => _onStatus(status);

  @override
  Future<void> close() async {
    closed = true;
    // The real channel reports `closed` when it is left on purpose.
    _onStatus(RealtimeLinkStatus.closed);
  }
}

void main() {
  late FakeTransport transport;
  late HoreliaRealtime realtime;

  setUp(() {
    transport = FakeTransport();
    realtime = HoreliaRealtime(transport);
  });

  test('joins the private topic only when someone listens', () {
    fakeAsync((async) {
      final stream = realtime.watch('agenda:est-1');
      expect(transport.links, isEmpty);

      final subscription = stream.listen((_) {});
      expect(transport.links, hasLength(1));
      expect(transport.last.topic, 'agenda:est-1');

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('listens of the same topic share one link, and each gets the '
      'signals', () {
    fakeAsync((async) {
      var home = 0;
      var detail = 0;
      final first = realtime.watch('client:p-1').listen((_) => home++);
      final second = realtime.watch('client:p-1').listen((_) => detail++);
      final other = realtime.watch('client:p-2').listen((_) {});
      expect(transport.links.map((link) => link.topic), [
        'client:p-1',
        'client:p-2',
      ]);

      transport.links.first
        ..status(RealtimeLinkStatus.subscribed)
        ..message();
      async.elapse(const Duration(milliseconds: 300));
      expect((home, detail), (1, 1));

      // The screen on top closes: the link stays for Início.
      unawaited(second.cancel());
      async.flushMicrotasks();
      expect(transport.links.first.closed, isFalse);
      transport.links.first.message();
      async.elapse(const Duration(milliseconds: 300));
      expect((home, detail), (2, 1));

      // The last listen leaves the topic; a new one joins it again.
      unawaited(first.cancel());
      async.flushMicrotasks();
      expect(transport.links.first.closed, isTrue);
      final again = realtime.watch('client:p-1').listen((_) {});
      expect(transport.links, hasLength(3));

      unawaited(again.cancel());
      unawaited(other.cancel());
      async.flushMicrotasks();
    });
  });

  test('emits a signal for a message, after the coalesce window', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('client:profile-1')
          .listen((_) => signals++);
      transport.last
        ..status(RealtimeLinkStatus.subscribed)
        ..message();

      async.elapse(const Duration(milliseconds: 299));
      expect(signals, 0);
      async.elapse(const Duration(milliseconds: 1));
      expect(signals, 1);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('joins signals that arrive within 300 ms into one', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('agenda:est-1')
          .listen((_) => signals++);
      final link = transport.last
        ..status(RealtimeLinkStatus.subscribed)
        ..message();
      async.elapse(const Duration(milliseconds: 100));
      link.message();
      async.elapse(const Duration(milliseconds: 100));
      link.message();
      async.elapse(const Duration(milliseconds: 100));
      expect(signals, 1);

      link.message();
      async.elapse(const Duration(milliseconds: 300));
      expect(signals, 2);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('the first join does not signal, a join after a drop does', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('agenda:est-1:staff-1')
          .listen((_) => signals++);
      final link = transport.last..status(RealtimeLinkStatus.subscribed);
      async.elapse(const Duration(seconds: 1));
      expect(signals, 0);

      link
        ..status(RealtimeLinkStatus.error)
        ..status(RealtimeLinkStatus.timedOut);
      async.elapse(const Duration(seconds: 1));
      expect(signals, 0);
      expect(transport.links, hasLength(1), reason: 'the transport retries');

      link.status(RealtimeLinkStatus.subscribed);
      async.elapse(const Duration(milliseconds: 300));
      expect(signals, 1);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('a link the server closed is opened again, with a growing wait', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('agenda:est-1')
          .listen((_) => signals++);
      transport.last
        ..status(RealtimeLinkStatus.subscribed)
        ..status(RealtimeLinkStatus.closed);
      async.flushMicrotasks();
      expect(transport.links.first.closed, isTrue);

      async.elapse(const Duration(milliseconds: 999));
      expect(transport.links, hasLength(1));
      async.elapse(const Duration(milliseconds: 1));
      expect(transport.links, hasLength(2));

      transport.last.status(RealtimeLinkStatus.closed);
      async.elapse(const Duration(milliseconds: 1999));
      expect(transport.links, hasLength(2));
      async.elapse(const Duration(milliseconds: 1));
      expect(transport.links, hasLength(3));

      transport.last.status(RealtimeLinkStatus.subscribed);
      async.elapse(const Duration(milliseconds: 300));
      expect(signals, 1, reason: 'something may have changed while down');

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('the wait to open again never passes the maximum', () {
    fakeAsync((async) {
      realtime = HoreliaRealtime(
        transport,
        maxRetryDelay: const Duration(seconds: 3),
      );
      final subscription = realtime.watch('agenda:est-1').listen((_) {});
      for (var i = 0; i < 4; i++) {
        transport.last.status(RealtimeLinkStatus.closed);
        async.elapse(const Duration(seconds: 3));
      }
      expect(transport.links, hasLength(5));

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });

  test('a renewed session hands its token to the channel', () {
    fakeAsync((async) {
      final subscription = realtime.watch('client:profile-1').listen((_) {});
      transport.tokens.add('token-2');
      async.flushMicrotasks();
      expect(transport.tokensHandedOver, ['token-2']);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
      transport.tokens.add('token-3');
      async.flushMicrotasks();
      expect(transport.tokensHandedOver, ['token-2']);
    });
  });

  test('cancelling leaves the topic and stops every signal', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('agenda:est-1')
          .listen((_) => signals++);
      final link = transport.last
        ..status(RealtimeLinkStatus.subscribed)
        ..message();

      unawaited(subscription.cancel());
      async.flushMicrotasks();
      expect(link.closed, isTrue);

      link
        ..message()
        ..status(RealtimeLinkStatus.subscribed);
      async.elapse(const Duration(seconds: 60));
      expect(signals, 0);
      expect(transport.links, hasLength(1), reason: 'never opened again');
    });
  });

  test('a late message from a replaced link is ignored', () {
    fakeAsync((async) {
      var signals = 0;
      final subscription = realtime
          .watch('agenda:est-1')
          .listen((_) => signals++);
      final first = transport.last..status(RealtimeLinkStatus.closed);
      async.elapse(const Duration(seconds: 1));

      first.message();
      async.elapse(const Duration(milliseconds: 300));
      expect(signals, 0);

      unawaited(subscription.cancel());
      async.flushMicrotasks();
    });
  });
}
