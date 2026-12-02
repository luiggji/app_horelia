import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Privacidade (CLI-63): whether she is signed in, and the request for a
/// copy of her data (spec 003, FR-037).
class PrivacyViewModel extends Cubit<PrivacyState> {
  PrivacyViewModel(this._notifications, this._accounts)
    : super(const PrivacyState.initial());

  final NotificationsRepository _notifications;
  final AccountRepository _accounts;

  /// "Baixar uma cópia dos meus dados": asks for the copy once; a second
  /// tap while asking does nothing (rule 13).
  Future<void> requestDataCopy() async {
    if (isClosed || state.copy == DataCopyStatus.requesting) return;
    emit(state.copyWith(copy: DataCopyStatus.requesting));
    final result = await _accounts.requestDataCopy();
    if (isClosed) return;
    emit(
      state.copyWith(
        copy: result is Success
            ? DataCopyStatus.requested
            : DataCopyStatus.failed,
      ),
    );
  }

  /// The answer to the request was shown.
  void copyAnswerShown() {
    if (isClosed) return;
    final copy = state.copy;
    if (copy == DataCopyStatus.requested || copy == DataCopyStatus.failed) {
      emit(state.copyWith(copy: DataCopyStatus.idle));
    }
  }

  /// Reads her preferences to know whether she is signed in, also when she
  /// comes back signed in. "Novidades e ofertas" is not on this screen
  /// until its own spec (spec 006, Q5).
  Future<void> load() async {
    // Called again when she comes back signed in, which may be after this
    // screen closed.
    if (isClosed) return;
    if (state is! PrivacySuccess) emit(const PrivacyState.loading());
    final result = await _notifications.preferences();
    if (isClosed) return;
    emit(switch (result) {
      Success() => const PrivacyState.success(),
      Failure(:final failure) => PrivacyState.failure(failure),
    });
  }
}
