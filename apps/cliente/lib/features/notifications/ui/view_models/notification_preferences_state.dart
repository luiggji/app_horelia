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

  /// What she chose. Each switch saves on its own; [saveFailure] is set
  /// when the last change could not be saved and went back.
  const factory NotificationPreferencesState.success(
    NotificationPreferences preferences, {
    AppFailure? saveFailure,

    /// The channels that are on, with the real agenda (spec 005, P8): the
    /// screen shows them in one line in place of the channel switches.
    /// Null keeps the switches of spec 002.
    NotificationChannels? channels,
  }) = NotificationPreferencesSuccess;

  /// The preferences could not load.
  const factory NotificationPreferencesState.failure(AppFailure failure) =
      NotificationPreferencesFailure;
}
