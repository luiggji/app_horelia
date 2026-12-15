import 'dart:async';

import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_core/horelia_core.dart';

/// An [EntryCheck] the test answers: each [token] waits for [answer], or
/// answers [next] right away when set.
class FakeEntryCheck implements EntryCheck {
  FakeEntryCheck({this.enabled = true, this.next});

  @override
  final bool enabled;

  /// The answer of every call, right away; null waits for [answer].
  Result<String?>? next;

  /// How many tokens were asked for.
  int calls = 0;

  /// Whether [cancel] was called.
  bool cancelled = false;

  final StreamController<EntryCheckStage> _stages =
      StreamController<EntryCheckStage>.broadcast(sync: true);
  Completer<Result<String?>>? _pending;
  EntryCheckStage _stage = EntryCheckStage.idle;

  @override
  EntryCheckStage get stage => _stage;

  @override
  Stream<EntryCheckStage> get stages => _stages.stream;

  /// Moves the check to [stage], as the page would.
  void moveTo(EntryCheckStage stage) {
    _stage = stage;
    _stages.add(stage);
  }

  @override
  Future<Result<String?>> token() {
    calls++;
    final now = next;
    if (now != null) return Future.value(now);
    return (_pending ??= Completer<Result<String?>>()).future;
  }

  /// Answers the token on its way.
  void answer(Result<String?> result) {
    final pending = _pending;
    _pending = null;
    moveTo(EntryCheckStage.idle);
    pending?.complete(result);
  }

  @override
  void cancel() {
    cancelled = true;
    answer(const Failure(ConflictFailure(code: EntryCheckCodes.cancelled)));
  }

  Future<void> dispose() => _stages.close();
}
