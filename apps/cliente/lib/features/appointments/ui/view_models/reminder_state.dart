import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

part 'reminder_state.freezed.dart';

@freezed
sealed class ReminderState with _$ReminderState {
  /// Before the appointment is known.
  const factory ReminderState.initial() = ReminderInitial;

  /// Loading the appointment.
  const factory ReminderState.loading() = ReminderLoading;

  /// Choosing when to be reminded (CLI-46).
  const factory ReminderState.success({
    required Appointment appointment,

    /// The choice on the screen, not saved yet.
    required ReminderLead lead,

    /// Saving.
    @Default(false) bool submitting,

    /// Why saving did not work.
    AppFailure? failure,

    /// The channels the reminder goes by (spec 005, R18); null when nobody
    /// asked, and the sheet keeps the words of spec 002.
    NotificationChannels? channels,
  }) = ReminderSuccess;

  /// Saved.
  const factory ReminderState.done({required Appointment appointment}) =
      ReminderDone;

  /// The appointment could not load.
  const factory ReminderState.failure(AppFailure failure) = ReminderFailure;
}
