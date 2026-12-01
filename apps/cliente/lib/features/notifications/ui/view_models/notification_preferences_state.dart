import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

part 'notification_preferences_state.freezed.dart';

@freezed
sealed class NotificationPreferencesState with _$NotificationPreferencesState {
  /// Before the first load.
  const factory NotificationPreferencesState.initial() =
      NotificationPreferencesInitial;

  /// Loading what she chose.
  const factory NotificationPreferencesState.loading() =
      NotificationPreferencesLoading;

  /// What she chose (spec 006, FR-030). Each switch saves on its own.
  const factory NotificationPreferencesState.success(
    NotificationPreferences preferences, {

    /// "Notificação do app" shows: Android with push in the build and the
    /// channel turned on by Horélia (FR-030, FR-018).
    @Default(false) bool showsPush,

    /// "E-mail" shows: the channel turned on by Horélia.
    @Default(false) bool showsEmail,

    /// The notifications are off on this phone: "Notificação do app" shows
    /// off, with the notice and "Abrir ajustes" (FR-016).
    @Default(false) bool offOnDevice,

    /// The switches being saved now: each one stays locked until its
    /// answer, and the screen does not close (flow rule 13).
    @Default(<PreferenceKey>{}) Set<PreferenceKey> saving,

    /// The lead of the reminder is being saved.
    @Default(false) bool savingLead,

    /// Set when the last change could not be saved and went back (FR-034).
    AppFailure? saveFailure,

    /// "Abrir ajustes" could not open the settings of the phone.
    @Default(false) bool settingsFailed,

    /// The channels she really gets her notices by now, for the sheet of
    /// the lead of the reminder (FR-037).
    @Default(NotificationChannels()) NotificationChannels activeChannels,
  }) = NotificationPreferencesSuccess;

  /// The preferences could not load; a guest is invited to sign in.
  const factory NotificationPreferencesState.failure(AppFailure failure) =
      NotificationPreferencesFailure;
}

/// Whether anything is being saved, so the screen stays.
extension NotificationPreferencesBusy on NotificationPreferencesState {
  bool get isSaving => switch (this) {
    NotificationPreferencesSuccess(:final saving, :final savingLead) =>
      saving.isNotEmpty || savingLead,
    _ => false,
  };
}
