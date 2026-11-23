import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/privacy_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Privacidade (CLI-63).
class PrivacyViewModel extends Cubit<PrivacyState> {
  PrivacyViewModel(this._notifications) : super(const PrivacyState.initial());

  final NotificationsRepository _notifications;

  /// Reads whether news and offers are on, also after she changed it.
  Future<void> load() async {
    // Called again when she comes back from another screen, which may be
    // after this one closed.
    if (isClosed) return;
    if (state is! PrivacySuccess) emit(const PrivacyState.loading());
    final result = await _notifications.preferences();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => PrivacyState.success(
        marketingEnabled: value.marketing,
      ),
      Failure(:final failure) => PrivacyState.failure(failure),
    });
  }
}
