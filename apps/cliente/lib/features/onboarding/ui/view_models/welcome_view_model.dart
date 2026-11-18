import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/auth_repository.dart';
import 'package:horelia_cliente/features/onboarding/ui/view_models/welcome_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// The welcome screens (CLI-02): only "continuar como convidada" needs the
/// view model; "entrar ou criar conta" is navigation.
class WelcomeViewModel extends Cubit<WelcomeState> {
  WelcomeViewModel(this._auth) : super(const WelcomeState.initial());

  final AuthRepository _auth;

  Future<void> continueAsGuest() async {
    emit(const WelcomeState.loading());
    final result = await _auth.continueAsGuest();
    if (isClosed) return;
    emit(switch (result) {
      Success() => const WelcomeState.success(),
      Failure(:final failure) => WelcomeState.failure(failure),
    });
  }
}
