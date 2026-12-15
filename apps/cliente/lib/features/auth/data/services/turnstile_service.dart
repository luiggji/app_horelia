import 'dart:async';
import 'dart:convert';

import 'package:horelia_cliente/features/auth/data/services/turnstile_page.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_core/horelia_core.dart';

/// The entry check by Turnstile (spec 010, FR-030, ADR-0039): the page
/// `turnstile.html`, in a web view the screen keeps out of sight, hands
/// over a token for the request of the code.
///
/// The page gives no sign before it asks something of her, so a check
/// with no answer after [revealAfter] comes into sight, in a sheet, where
/// the challenge (if any) can be answered; a page that says it needs her
/// (`{"interactive": true}`) comes into sight right away. With no answer
/// after [giveUpAfter] in all, or an error of the page, the check fails.
class TurnstileService implements EntryCheck {
  TurnstileService({
    required this._page,
    required this._view,
    this.revealAfter = const Duration(seconds: 4),
    this.giveUpAfter = const Duration(seconds: 60),
  });

  final Uri? _page;
  final TurnstilePage _view;

  /// How long the check stays out of sight before it is shown.
  final Duration revealAfter;

  /// How long the check may take in all, shown or not.
  final Duration giveUpAfter;

  final StreamController<EntryCheckStage> _stages =
      StreamController<EntryCheckStage>.broadcast();
  StreamSubscription<String>? _messages;
  Completer<Result<String?>>? _pending;
  Timer? _reveal;
  Timer? _giveUp;
  EntryCheckStage _stage = EntryCheckStage.idle;

  @override
  bool get enabled => _page != null;

  @override
  EntryCheckStage get stage => _stage;

  @override
  Stream<EntryCheckStage> get stages => _stages.stream;

  @override
  Future<Result<String?>> token() {
    final page = _page;
    if (page == null) return Future.value(const Success(null));
    final pending = _pending;
    if (pending != null) return pending.future;
    final answer = _pending = Completer<Result<String?>>();
    _messages ??= _view.messages.listen(_onMessage);
    _setStage(EntryCheckStage.invisible);
    _reveal = Timer(revealAfter, () => _setStage(EntryCheckStage.challenge));
    _giveUp = Timer(giveUpAfter, () => _finish(_failed));
    unawaited(
      _view
          .open(page)
          .then<void>((_) {}, onError: (Object _) => _finish(_failed)),
    );
    return answer.future;
  }

  @override
  void cancel() =>
      _finish(const Failure(ConflictFailure(code: EntryCheckCodes.cancelled)));

  static const Failure<String?> _failed = Failure(
    ConflictFailure(code: EntryCheckCodes.failed),
  );

  void _onMessage(String raw) {
    if (_pending == null) return;
    final Object? message;
    try {
      message = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (message is! Map) return;
    switch (message) {
      case {'token': final String token} when token.isNotEmpty:
        _finish(Success(token));
      case {'error': _}:
        _finish(_failed);
      case {'interactive': true}:
        _reveal?.cancel();
        _setStage(EntryCheckStage.challenge);
    }
  }

  void _finish(Result<String?> result) {
    final pending = _pending;
    if (pending == null) return;
    _pending = null;
    _reveal?.cancel();
    _giveUp?.cancel();
    _setStage(EntryCheckStage.idle);
    // A token is good once: the page goes, so nothing more comes from it.
    unawaited(_view.close().then<void>((_) {}, onError: (Object _) {}));
    pending.complete(result);
  }

  void _setStage(EntryCheckStage stage) {
    if (_stage == stage) return;
    _stage = stage;
    _stages.add(stage);
  }

  /// Stops listening to the page.
  Future<void> dispose() async {
    cancel();
    await _messages?.cancel();
    await _stages.close();
  }
}
