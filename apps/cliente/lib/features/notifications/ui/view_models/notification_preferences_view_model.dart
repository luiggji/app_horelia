import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Preferências de notificação (CLI-62): what to receive and by which
/// channel. Each switch saves as soon as it is tapped.
class NotificationPreferencesViewModel
    extends Cubit<NotificationPreferencesState> {
  NotificationPreferencesViewModel(
    this._notifications, {
    this.showsActiveChannels = false,
  }) : super(const NotificationPreferencesState.initial());

  final NotificationsRepository _notifications;

  /// With the real agenda only the lead of the reminder is saved (spec 005,
  /// P8): the channel switches give way to a line with the channels on.
  final bool showsActiveChannels;

  NotificationChannels? _channels;

  // What the back end has, and the change that put it there: where a change
  // that fails goes back to.
  NotificationPreferences? _saved;
  int _savedChange = 0;

  // Only the answer of the latest change decides what is on screen.
  int _change = 0;

  /// Loads the preferences, also to try again.
  Future<void> load() async {
    emit(const NotificationPreferencesState.loading());
    final (result, channels) = await (
      _notifications.preferences(),
      _activeChannels(),
    ).wait;
    if (isClosed) return;
    _channels = channels;
    switch (result) {
      case Success(:final value):
        _saved = value;
        emit(_showing(value));
      case Failure(:final failure):
        emit(NotificationPreferencesState.failure(failure));
    }
  }

  /// Shows [preferences] at once and saves them. If saving fails, the
  /// screen goes back to what was saved and says so.
  Future<void> change(NotificationPreferences preferences) async {
    if (state is! NotificationPreferencesSuccess) return;
    final change = ++_change;
    emit(_showing(preferences));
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
        if (latest) emit(_showing(value));
      case Failure(:final failure):
        if (latest) {
          emit(_showing(_saved ?? preferences, saveFailure: failure));
        }
    }
  }

  NotificationPreferencesState _showing(
    NotificationPreferences preferences, {
    AppFailure? saveFailure,
  }) => NotificationPreferencesState.success(
    preferences,
    saveFailure: saveFailure,
    channels: _channels,
  );

  /// The channels on, when the screen shows them; only the list of the app
  /// when they do not load, which is always on.
  Future<NotificationChannels?> _activeChannels() async {
    if (!showsActiveChannels) return null;
    return switch (await _notifications.activeChannels()) {
      Success(:final value) => value,
      Failure() => const NotificationChannels(),
    };
  }
}
