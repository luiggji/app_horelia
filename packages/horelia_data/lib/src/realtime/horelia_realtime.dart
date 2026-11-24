import 'dart:async';
import 'dart:math' as math;

import 'package:horelia_data/src/realtime/realtime_transport.dart';
import 'package:horelia_data/src/realtime/supabase_realtime_transport.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live signals from the database (ADR-0029).
///
/// The database sends only a signal ("something changed in this topic"),
/// never data. Whoever listens fetches again through the read function, which
/// applies the access rules. Topics are private: `client:<profile_id>`,
/// `agenda:<establishment_id>` and
/// `agenda:<establishment_id>:<staff_member_id>`.
final class HoreliaRealtime {
  /// Creates the helper over a transport.
  ///
  /// `coalesceWindow` joins signals that arrive close together into one.
  /// `retryDelay` and `maxRetryDelay` bound the wait before a link that the
  /// server closed is opened again (doubling each time).
  HoreliaRealtime(
    this._transport, {
    this._coalesceWindow = const Duration(milliseconds: 300),
    this._retryDelay = const Duration(seconds: 1),
    this._maxRetryDelay = const Duration(seconds: 30),
  });

  /// Creates the helper over the Supabase Realtime client.
  factory HoreliaRealtime.supabase(SupabaseClient client) =>
      HoreliaRealtime(SupabaseRealtimeTransport(client));

  final RealtimeTransport _transport;
  final Duration _coalesceWindow;
  final Duration _retryDelay;
  final Duration _maxRetryDelay;

  /// Signals of the private [topic].
  ///
  /// - Listening joins the topic; cancelling leaves it. Each listen has its
  ///   own link.
  /// - Signals that arrive within the coalesce window (300 ms) become one.
  /// - Joining again after the link dropped emits one signal, because
  ///   something may have changed while it was down. The first join does
  ///   not: the screen has just fetched.
  /// - A renewed session hands its token to the channel, so a private topic
  ///   keeps authorized.
  /// - A link the server closed is opened again, with a growing wait.
  Stream<void> watch(String topic) {
    late _TopicWatch watch;
    final controller = StreamController<void>(
      onListen: () => watch.start(),
      onCancel: () => watch.stop(),
    );
    watch = _TopicWatch(
      topic: topic,
      transport: _transport,
      emit: () => controller.add(null),
      coalesceWindow: _coalesceWindow,
      retryDelay: _retryDelay,
      maxRetryDelay: _maxRetryDelay,
    );
    return controller.stream;
  }
}

/// The life of one listen of [HoreliaRealtime.watch].
final class _TopicWatch {
  _TopicWatch({
    required this.topic,
    required this.transport,
    required this.emit,
    required this.coalesceWindow,
    required this.retryDelay,
    required this.maxRetryDelay,
  });

  final String topic;
  final RealtimeTransport transport;
  final void Function() emit;
  final Duration coalesceWindow;
  final Duration retryDelay;
  final Duration maxRetryDelay;

  RealtimeLink? _link;
  int _generation = 0;
  bool _stopped = false;
  bool _joinedBefore = false;
  int _retries = 0;
  Timer? _coalesceTimer;
  Timer? _retryTimer;
  StreamSubscription<String>? _tokens;

  void start() {
    _tokens = transport.accessTokenRefreshes.listen(
      (token) => unawaited(transport.updateAccessToken(token)),
    );
    _open();
  }

  Future<void> stop() async {
    _stopped = true;
    _generation++;
    _coalesceTimer?.cancel();
    _retryTimer?.cancel();
    final link = _link;
    _link = null;
    await Future.wait([?link?.close(), ?_tokens?.cancel()]);
    _tokens = null;
  }

  void _open() {
    final generation = ++_generation;
    _link = transport.open(
      topic,
      onMessage: () {
        if (generation == _generation) _signal();
      },
      onStatus: (status) {
        if (generation == _generation) _onStatus(status);
      },
    );
  }

  void _onStatus(RealtimeLinkStatus status) {
    switch (status) {
      case RealtimeLinkStatus.subscribed:
        _retries = 0;
        if (_joinedBefore) _signal();
        _joinedBefore = true;
      case RealtimeLinkStatus.closed:
        _reopenLater();
      case RealtimeLinkStatus.error:
      case RealtimeLinkStatus.timedOut:
        // The transport rejoins by itself; the next `subscribed` signals.
        break;
    }
  }

  void _reopenLater() {
    if (_stopped) return;
    _generation++;
    final closed = _link;
    _link = null;
    unawaited(closed?.close());
    final factor = math.pow(2, math.min(_retries, 10)).toInt();
    _retries++;
    final wait = retryDelay * factor;
    _retryTimer = Timer(wait > maxRetryDelay ? maxRetryDelay : wait, () {
      if (!_stopped) _open();
    });
  }

  void _signal() {
    if (_stopped || _coalesceTimer != null) return;
    _coalesceTimer = Timer(coalesceWindow, () {
      _coalesceTimer = null;
      if (!_stopped) emit();
    });
  }
}
