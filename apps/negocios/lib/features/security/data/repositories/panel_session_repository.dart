import 'package:flutter/painting.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/app/access/draft_store.dart';
import 'package:horelia_negocios/features/security/domain/repositories/session_repository.dart';

/// [SessionRepository] over the account of `horelia_auth` and the storage
/// of the panel (the browser or the tab of the salon computer, FR-028).
class PanelSessionRepository implements SessionRepository {
  PanelSessionRepository({
    required this._auth,
    required this._storage,
    required this._drafts,
    this.forgetPreferences,
    this.beforeSignOut,
    VoidCallback? forgetImages,
  }) : _forgetImages = forgetImages ?? _clearImages;

  final AuthRepository _auth;
  final PanelSessionStorage _storage;
  final DraftStore _drafts;
  final VoidCallback _forgetImages;

  /// Puts the preferences of the device back as new (the agenda legend).
  final Future<void> Function()? forgetPreferences;

  /// What goes before every sign-out of hers, such as the browser notices
  /// of this browser (spec 010, FR-046).
  final Future<void> Function()? beforeSignOut;

  static void _clearImages() {
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }

  @override
  bool get sharedDevice => _storage.sharedDevice;

  @override
  Future<void> useSharedDevice({required bool shared}) =>
      _storage.useSharedDevice(shared: shared);

  /// The refusal when this device signed out but the others could not be
  /// ended: "Você saiu deste aparelho, mas não conseguimos encerrar os
  /// outros."
  static const String signedOutHereOnly = 'signed_out_here_only';

  @override
  Future<Result<void>> signOutEverywhere() async {
    await beforeSignOut?.call();
    final result = await _auth.signOut(everywhere: true);
    if (result case Failure(:final failure)) {
      final session = await _auth.currentSession();
      // Still signed in: nothing changed, the screen keeps what it shows.
      if (session case Success(value: AuthSession.signedIn)) {
        return Failure(failure);
      }
      _forgetLocal();
      return Failure(ConflictFailure(code: signedOutHereOnly, cause: failure));
    }
    _forgetLocal();
    return result;
  }

  @override
  Future<Result<void>> switchPerson() async {
    await beforeSignOut?.call();
    final result = await _auth.signOut();
    _forgetLocal();
    await forgetPreferences?.call();
    await _storage.removePersistedSession();
    return result;
  }

  void _forgetLocal() {
    _drafts.clear();
    _forgetImages();
  }
}
