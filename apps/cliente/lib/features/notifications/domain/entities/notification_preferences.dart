import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_preferences.freezed.dart';

/// How long before an appointment its reminder comes.
enum ReminderLead {
  /// 30 minutes before.
  minutes30(Duration(minutes: 30)),

  /// 2 hours before.
  hours2(Duration(hours: 2)),

  /// 6 hours before.
  hours6(Duration(hours: 6)),

  /// 24 hours before.
  hours24(Duration(hours: 24));

  ReminderLead(this.duration);

  /// The time before the appointment.
  final Duration duration;
}

/// What the client chose to receive and by which channel (CLI-62).
///
/// Confirmations and reminders of an appointment are not here: they are
/// part of booking and cannot be turned off. News and offers start off and
/// are a consent of their own (`CLAUDE.md`, section 13).
@freezed
abstract class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    /// How long before an appointment the reminder comes.
    @Default(ReminderLead.hours24) ReminderLead reminderLead,

    /// A time that opened for her on a waiting list.
    @Default(true) bool waitlist,

    /// The reminder that a service is due again.
    @Default(true) bool careReminders,

    /// News and offers.
    @Default(false) bool marketing,

    /// By a notification of the app.
    @Default(true) bool push,

    /// By WhatsApp.
    @Default(true) bool whatsapp,

    /// By e-mail.
    @Default(false) bool email,
  }) = _NotificationPreferences;
}
