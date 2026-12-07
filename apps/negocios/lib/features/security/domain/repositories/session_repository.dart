import 'package:horelia_core/horelia_core.dart';

/// The session of the panel beyond "Sair" (spec 010): every place at once,
/// and the salon computer.
abstract interface class SessionRepository {
  /// The refusal when this device signed out but the others could not be
  /// ended: "Você saiu deste aparelho, mas não conseguimos encerrar os
  /// outros."
  static const String signedOutHereOnly = 'signed_out_here_only';

  /// "Sair de todos os lugares" (FR-029): the history first, then every
  /// session of the account; in Horélia Negócios it holds at once. Nothing
  /// changes when the first step fails.
  Future<Result<void>> signOutEverywhere();

  /// "Trocar de pessoa" on the salon computer (FR-028): signs out and
  /// leaves nothing of her in the browser (tab, drafts, images, agenda
  /// preferences).
  Future<Result<void>> switchPerson();

  /// Whether this tab is the salon computer.
  bool get sharedDevice;

  /// Picks where the session of the next sign-in lives: the tab on the
  /// salon computer, the browser otherwise.
  Future<void> useSharedDevice({required bool shared});
}
