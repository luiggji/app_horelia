import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';

/// Where the entry check is, for the screen that hosts it (spec 010,
/// FR-030): out of sight while it checks, in a sheet when it asks
/// something of her.
class EntryCheckViewModel extends Cubit<EntryCheckStage> {
  EntryCheckViewModel(this._check) : super(_check.stage) {
    _changes = _check.stages.listen(emit);
  }

  final EntryCheck _check;
  late final StreamSubscription<EntryCheckStage> _changes;

  /// Whether this build checks at all.
  bool get enabled => _check.enabled;

  /// She closed the sheet of the challenge: the request goes back to the
  /// form, with no message.
  void cancel() {
    if (state == EntryCheckStage.challenge) _check.cancel();
  }

  @override
  Future<void> close() async {
    await _changes.cancel();
    await super.close();
  }
}
