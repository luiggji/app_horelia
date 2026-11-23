import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';

/// The group a notification sits in (CLI-51).
enum NotificationPeriod {
  /// Sent today.
  today,

  /// Sent in the six days before today.
  thisWeek,

  /// Older than that.
  earlier,
}

/// Where a notification sent at [sentAt] sits, seen from [nowUtc]. Days are
/// the ones of the time zone the notification came with, never of the phone.
NotificationPeriod notificationPeriod(ZonedDateTime sentAt, DateTime nowUtc) {
  final daysAgo = _daysAgo(sentAt, nowUtc);
  if (daysAgo <= 0) return NotificationPeriod.today;
  return daysAgo < 7 ? NotificationPeriod.thisWeek : NotificationPeriod.earlier;
}

/// When a notification came: "Agora", "Há 10 min" and "Há 1 h" today,
/// "Segunda, 16:00" in the last days and "13/11, 16:00" before that.
String formatNotificationTime(
  AppLocalizations l10n,
  ZonedDateTime sentAt,
  DateTime nowUtc,
) {
  final time = formatTime(sentAt);
  switch (notificationPeriod(sentAt, nowUtc)) {
    case NotificationPeriod.today:
      final elapsed = nowUtc.difference(sentAt.utc);
      if (elapsed.inMinutes < 1) return l10n.timeNow;
      if (elapsed.inHours < 1) return l10n.timeMinutesAgo(elapsed.inMinutes);
      return l10n.timeHoursAgo(elapsed.inHours);
    case NotificationPeriod.thisWeek:
      return l10n.dayAndTime(
        capitalize(l10n.weekdayName('d${sentAt.weekday}')),
        time,
      );
    case NotificationPeriod.earlier:
      String two(int value) => value.toString().padLeft(2, '0');
      return l10n.dayAndTime('${two(sentAt.day)}/${two(sentAt.month)}', time);
  }
}

// Whole days from the day of [sentAt] to today, both at midnight in its
// zone. A day with a clock change has 23 or 25 hours, so hours are rounded.
int _daysAgo(ZonedDateTime sentAt, DateTime nowUtc) {
  final today = ZonedDateTime.fromUtc(nowUtc, sentAt.zone).startOfDay();
  return (today.utc.difference(sentAt.startOfDay().utc).inHours / 24).round();
}
