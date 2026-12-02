import 'dart:async';

/// The live signals of the topic `client:<id>` of whoever is signed in,
/// following the session: when the account changes (signed out, another
/// account signed in on the same phone), it leaves the old topic, joins the
/// new one (none for a guest) and signals once, so the screen reads again
/// for the account now on it.
///
/// [accountId] reads the account of the session; [accountChanges] says the
/// session may have changed (any auth event; an unchanged account does
/// nothing); [signals] joins a topic (`HoreliaRealtime.watch`).
Stream<void> accountSignals({
  required String? Function() accountId,
  required Stream<void> Function(String topic) signals,
  required Stream<void> Function() accountChanges,
}) {
  late final _AccountSignals follower;
  final controller = StreamController<void>(
    onListen: () => follower.start(),
    onCancel: () => follower.stop(),
  );
  follower = _AccountSignals(
    accountId: accountId,
    signals: signals,
    accountChanges: accountChanges,
    emit: () => controller.add(null),
  );
  return controller.stream;
}

/// No changes of the session (tests and the screens without one).
Stream<void> noAccountChanges() => const Stream.empty();

final class _AccountSignals {
  _AccountSignals({
    required this.accountId,
    required this.signals,
    required this.accountChanges,
    required this.emit,
  });

  final String? Function() accountId;
  final Stream<void> Function(String topic) signals;
  final Stream<void> Function() accountChanges;
  final void Function() emit;

  String? _account;
  StreamSubscription<void>? _topic;
  StreamSubscription<void>? _changes;

  void start() {
    _follow(accountId());
    _changes = accountChanges().listen((_) {
      final next = accountId();
      if (next == _account) return;
      _follow(next);
      emit();
    });
  }

  void _follow(String? account) {
    _account = account;
    unawaited(_topic?.cancel());
    _topic = account == null
        ? null
        : signals('client:$account').listen((_) => emit());
  }

  Future<void> stop() async {
    await Future.wait([?_topic?.cancel(), ?_changes?.cancel()]);
    _topic = null;
    _changes = null;
  }
}
