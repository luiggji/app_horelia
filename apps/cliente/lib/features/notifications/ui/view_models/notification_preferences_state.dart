import 'package:freezed_annotation/freezed_annotation.dart';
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
  }) = NotificationPreferencesSuccess;

  /// The preferences could not load.
  const factory NotificationPreferencesState.failure(AppFailure failure) =
      NotificationPreferencesFailure;
}
