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

/// One switch of CLI-62 that the client turns on and off (spec 006, FR-030).
enum PreferenceKey {
  /// "Vagas da lista de espera".
  waitlist,

  /// "Notificação do app".
  push,

  /// "E-mail".
  email,

  /// "Como foi o atendimento": the invitation to review a visit (spec 007).
  reviewInvitation,
}

/// What the client chose to receive and by which channel (CLI-62, spec 006,
/// research R8). Kept on the server, by account, for every device.
///
/// Confirmations and reminders of an appointment are not here: they are
/// part of booking and cannot be turned off (FR-032). The defaults of an
/// account that never chose are all on (Q3).
@freezed
abstract class NotificationPreferences with _$NotificationPreferences {
  const factory NotificationPreferences({
    /// How long before an appointment the reminder comes.
    @Default(ReminderLead.hours24) ReminderLead reminderLead,

    /// A time that opened for her on a waiting list.
    @Default(true) bool waitlist,

    /// By a notification of the app.
    @Default(true) bool push,

    /// By e-mail.
    @Default(true) bool email,

    /// The invitation to review a visit after it (spec 007).
    @Default(true) bool reviewInvitation,
  }) = _NotificationPreferences;

  const NotificationPreferences._();

  /// The value of [key].
  bool valueOf(PreferenceKey key) => switch (key) {
    PreferenceKey.waitlist => waitlist,
    PreferenceKey.push => push,
    PreferenceKey.email => email,
    PreferenceKey.reviewInvitation => reviewInvitation,
  };

  /// These preferences with [key] set to [value].
  NotificationPreferences withValue(PreferenceKey key, {required bool value}) =>
      switch (key) {
        PreferenceKey.waitlist => copyWith(waitlist: value),
        PreferenceKey.push => copyWith(push: value),
        PreferenceKey.email => copyWith(email: value),
        PreferenceKey.reviewInvitation => copyWith(reviewInvitation: value),
      };
}
