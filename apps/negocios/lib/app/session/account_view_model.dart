import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';

/// The account in the top bar: the name, when the account has one, and
/// "Sair". Signing out works without a connection too; the router then goes
/// to the sign-in (rule 16).
class AccountViewModel extends Cubit<String?> {
  AccountViewModel(
    this._auth, {
    String? Function()? currentName,
    this._beforeSignOut,
  }) : _currentName = currentName,
       super(currentName?.call());

  final AuthRepository _auth;
  final String? Function()? _currentName;

  /// Spec 010: what leaves with the account first (the notices of this
  /// browser, FR-046); never stops the sign out.
  final Future<void> Function()? _beforeSignOut;
  bool _signingOut = false;

  /// Reads the name again.
  void refresh() => emit(_currentName?.call());

  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      await _beforeSignOut?.call();
    } on Object {
      // Signing out goes on.
    }
    await _auth.signOut();
    _signingOut = false;
  }
}
