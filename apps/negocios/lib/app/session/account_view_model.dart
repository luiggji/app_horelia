import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_auth/horelia_auth.dart';

/// The account in the top bar: the name, when the account has one, and
/// "Sair". Signing out works without a connection too; the router then goes
/// to the sign-in (rule 16).
class AccountViewModel extends Cubit<String?> {
  AccountViewModel(this._auth, {String? Function()? currentName})
    : _currentName = currentName,
      super(currentName?.call());

  final AuthRepository _auth;
  final String? Function()? _currentName;
  bool _signingOut = false;

  /// Reads the name again.
  void refresh() => emit(_currentName?.call());

  Future<void> signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    await _auth.signOut();
    _signingOut = false;
  }
}
