import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Preferências de notificação (CLI-62): what to receive and by which
/// channel. Each switch saves as soon as it is tapped.
class NotificationPreferencesViewModel
    extends Cubit<NotificationPreferencesState> {
  NotificationPreferencesViewModel(this._notifications)
    : super(const NotificationPreferencesState.initial());

  final NotificationsRepository _notifications;

  // What the back end has, and the change that put it there: where a change
  // that fails goes back to.
  NotificationPreferences? _saved;
  int _savedChange = 0;

  // Only the answer of the latest change decides what is on screen.
  int _change = 0;

  /// Loads the preferences, also to try again.
  Future<void> load() async {
    emit(const NotificationPreferencesState.loading());
    final result = await _notifications.preferences();
    if (isClosed) return;
    switch (result) {
      case Success(:final value):
        _saved = value;
        emit(NotificationPreferencesState.success(value));
      case Failure(:final failure):
        emit(NotificationPreferencesState.failure(failure));
    }
  }

  /// Shows [preferences] at once and saves them. If saving fails, the
  /// screen goes back to what was saved and says so.
  Future<void> change(NotificationPreferences preferences) async {
    if (state is! NotificationPreferencesSuccess) return;
    final change = ++_change;
    emit(NotificationPreferencesState.success(preferences));
    final result = await _notifications.savePreferences(preferences);
    if (isClosed) return;
    final latest = change == _change;
    switch (result) {
      case Success(:final value):
        // An older change that answers late does not replace a newer one.
        if (change > _savedChange) {
          _saved = value;
          _savedChange = change;
        }
        if (latest) emit(NotificationPreferencesState.success(value));
      case Failure(:final failure):
        if (latest) {
          emit(
            NotificationPreferencesState.success(
              _saved ?? preferences,
              saveFailure: failure,
            ),
          );
        }
    }
  }
}
