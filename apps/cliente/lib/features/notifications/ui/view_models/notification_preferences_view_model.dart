import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_core/horelia_core.dart';

/// Preferências de notificação (CLI-62, spec 006): what to receive and by
/// which channel, kept on the server. Each switch saves on its own, locked
/// while it saves, and goes back with the notice when it fails (FR-034).
class NotificationPreferencesViewModel
    extends Cubit<NotificationPreferencesState> {
  NotificationPreferencesViewModel(
    this._notifications,
    this._push, {
    Stream<void> Function()? resumes,
    this._analytics = const DisabledAnalytics(),
  }) : super(const NotificationPreferencesState.initial()) {
    // Back from the settings of the phone, or from anywhere else: the
    // permission may have changed (FR-016).
    _resumes = resumes?.call().listen((_) => unawaited(refreshPermission()));
  }

  final NotificationsRepository _notifications;
  final PushRepository _push;
  final Analytics _analytics;
  StreamSubscription<void>? _resumes;

  NotificationChannels _channels = const NotificationChannels();
  PushPermission _permission = PushPermission.unsupported;
  bool _openingSettings = false;

  @override
  Future<void> close() async {
    await _resumes?.cancel();
    await super.close();
  }

  /// Loads the preferences, the channels on and the permission of the
  /// phone, also to try again and after a guest signs in.
  Future<void> load() async {
    if (state.isSaving) return;
    emit(const NotificationPreferencesState.loading());
    final (preferences, channels, permission) = await (
      _notifications.preferences(),
      _notifications.activeChannels(),
      _push.permission(),
    ).wait;
    if (isClosed) return;
    // A channel that does not load is not offered: never a switch for a
    // channel that may be off.
    _channels = channels.valueOrNull ?? const NotificationChannels();
    _permission = permission.valueOrNull ?? PushPermission.unsupported;
    switch (preferences) {
      case Success(:final value):
        emit(_showing(value));
      case Failure(:final failure):
        emit(NotificationPreferencesState.failure(failure));
    }
  }

  /// Reads the permission of the phone again, as she comes back to the app.
  Future<void> refreshPermission() async {
    if (state is! NotificationPreferencesSuccess) return;
    final permission = await _push.permission();
    if (isClosed) return;
    final current = state;
    if (current is! NotificationPreferencesSuccess) return;
    _permission = permission.valueOrNull ?? _permission;
    emit(
      _fresh(
        current.copyWith(showsPush: _showsPush, offOnDevice: _offOnDevice),
      ),
    );
  }

  /// Turns [key] to [value] at once and saves it. A switch being saved
  /// ignores more taps; a failure puts it back and says so.
  Future<void> toggle(PreferenceKey key, {required bool value}) async {
    final current = state;
    if (current is! NotificationPreferencesSuccess ||
        current.saving.contains(key) ||
        current.preferences.valueOf(key) == value) {
      return;
    }
    final before = current.preferences.valueOf(key);
    emit(
      _fresh(
        current.copyWith(
          preferences: current.preferences.withValue(key, value: value),
          saving: {...current.saving, key},
          saveFailure: null,
        ),
      ),
    );
    final result = await _notifications.setPreference(key, value: value);
    if (isClosed) return;
    final now = state;
    if (now is! NotificationPreferencesSuccess) return;
    final saving = {...now.saving}..remove(key);
    switch (result) {
      case Success(value: final saved):
        unawaited(
          _analytics.track(
            'push_preference_changed',
            properties: {'key': _eventKey(key), 'value': value},
          ),
        );
        // The other switches still saving keep what she chose.
        var shown = now.preferences.withValue(key, value: saved.valueOf(key));
        shown = shown.copyWith(reminderLead: saved.reminderLead);
        emit(_fresh(now.copyWith(preferences: shown, saving: saving)));
      case Failure(:final failure):
        emit(
          _fresh(
            now.copyWith(
              preferences: now.preferences.withValue(key, value: before),
              saving: saving,
              saveFailure: failure,
            ),
          ),
        );
    }
  }

  /// Saves the lead of the reminder chosen on its sheet (CLI-46).
  Future<void> changeReminderLead(ReminderLead lead) async {
    final current = state;
    if (current is! NotificationPreferencesSuccess ||
        current.savingLead ||
        current.preferences.reminderLead == lead) {
      return;
    }
    final before = current.preferences.reminderLead;
    emit(
      current.copyWith(
        preferences: current.preferences.copyWith(reminderLead: lead),
        savingLead: true,
        saveFailure: null,
      ),
    );
    final result = await _notifications.saveReminderLead(lead);
    if (isClosed) return;
    final now = state;
    if (now is! NotificationPreferencesSuccess) return;
    emit(switch (result) {
      Success(:final value) => now.copyWith(
        preferences: now.preferences.copyWith(reminderLead: value.reminderLead),
        savingLead: false,
      ),
      Failure(:final failure) => now.copyWith(
        preferences: now.preferences.copyWith(reminderLead: before),
        savingLead: false,
        saveFailure: failure,
      ),
    });
  }

  /// "Abrir ajustes": the notification settings of Horélia on the phone. A
  /// second tap while it opens does nothing.
  Future<void> openSettings() async {
    final current = state;
    if (current is! NotificationPreferencesSuccess || _openingSettings) return;
    _openingSettings = true;
    emit(current.copyWith(settingsFailed: false));
    final result = await _push.openSystemSettings();
    _openingSettings = false;
    if (isClosed) return;
    final now = state;
    if (now is NotificationPreferencesSuccess && result is Failure) {
      emit(now.copyWith(settingsFailed: true));
    }
  }

  /// The key in the event, as the server names it.
  static String _eventKey(PreferenceKey key) => switch (key) {
    PreferenceKey.waitlist => 'waitlist_opening',
    PreferenceKey.push => 'push',
    PreferenceKey.email => 'email',
    PreferenceKey.reviewInvitation => 'review_invitation',
  };

  bool get _showsPush =>
      _channels.push && _permission != PushPermission.unsupported;

  bool get _offOnDevice => _showsPush && _permission != PushPermission.granted;

  NotificationPreferencesState _showing(NotificationPreferences preferences) =>
      _fresh(
        NotificationPreferencesSuccess(
          preferences,
          showsPush: _showsPush,
          showsEmail: _channels.email,
          offOnDevice: _offOnDevice,
        ),
      );

  /// [state] with the channels she gets by worked out again.
  NotificationPreferencesSuccess _fresh(NotificationPreferencesSuccess state) =>
      state.copyWith(
        activeChannels: GetActiveChannels.combine(
          _channels,
          state.preferences,
          _permission,
        ),
      );
}
