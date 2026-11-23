import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_core/horelia_core.dart';

/// What the demonstration client did with her notifications, kept in
/// memory: the ones she read and what she chose to receive.
class DemoNotificationsMemory {
  final Set<String> readIds = {...DemoNotifications.readFromTheStart};

  NotificationPreferences preferences = const NotificationPreferences();
}

/// The notifications of the demonstration (spec 002, data-model.md), as on
/// CLI-51: two of today that were not read and three of the last days.
/// Their times are relative to "now", so they never look old. Never real
/// data.
abstract final class DemoNotifications {
  static const String confirmed = 'notification-confirmed';
  static const String waitlist = 'notification-waitlist';
  static const String review = 'notification-review';
  static const String reminder = 'notification-reminder';
  static const String care = 'notification-care';

  /// The ones of the last days, already read.
  static const Set<String> readFromTheStart = {review, reminder, care};

  /// The list seen from [now], newest first.
  static List<NotificationItem> all(DateTime now, {required Set<String> read}) {
    final today = ZonedDateTime.fromUtc(now, DemoPlaces.timeZone);
    ZonedDateTime daysAgo(int days, int hour, [int minute = 0]) =>
        ZonedDateTime.local(
          DemoPlaces.timeZone,
          today.year,
          today.month,
          today.day - days,
          hour,
          minute,
        );
    // The confirmed appointment is the one of Início: today at 16:00 while
    // it is still ahead, otherwise tomorrow.
    final appointmentToday = today.isBefore(daysAgo(0, 16));
    const studio = DemoPlaces.studioBelaFlor;
    const dalia = DemoPlaces.espacoDalia;
    const iris = DemoPlaces.atelieIris;
    // The reminder and the review ask about the past blow-dry at Dália; the
    // care reminder counts the days since the past lashes at Íris.
    final blowDry = DemoAppointments.pastDaliaBlowDryStart(now);
    final careSent = daysAgo(4, 10);
    final lashes = DemoAppointments.pastLashesStart(now);
    final lashesDays = DateTime.utc(
      careSent.year,
      careSent.month,
      careSent.day,
    ).difference(DateTime.utc(lashes.year, lashes.month, lashes.day)).inDays;
    return [
      NotificationItem(
        id: confirmed,
        kind: NotificationKind.appointmentConfirmed,
        title: 'Horário confirmado',
        body:
            'O ${studio.name} confirmou a sua manicure em gel de '
            '${appointmentToday ? 'hoje' : 'amanhã'}, às 16:00.',
        sentAt: today.add(const Duration(minutes: -10)),
        appointmentId: DemoAppointments.nextId,
        placeSlug: studio.slug,
      ),
      NotificationItem(
        id: waitlist,
        kind: NotificationKind.waitlistOpening,
        title: 'Abriu uma vaga',
        body:
            'O ${dalia.name} tem horário amanhã, às 10:00. Quem confirmar '
            'primeiro fica com ele.',
        sentAt: today.add(const Duration(hours: -1)),
        placeSlug: dalia.slug,
      ),
      NotificationItem(
        id: review,
        kind: NotificationKind.reviewRequest,
        title: 'Como foi?',
        body: 'Conte como foi a sua escova modelada no ${dalia.name}.',
        sentAt: blowDry.add(const Duration(hours: 2, minutes: 30)),
        placeSlug: dalia.slug,
      ),
      NotificationItem(
        id: reminder,
        kind: NotificationKind.appointmentReminder,
        title: 'Lembrete do seu horário',
        body: 'Amanhã, às 16:00: Escova modelada no ${dalia.name}.',
        sentAt: blowDry.plusDays(-1),
        placeSlug: dalia.slug,
      ),
      NotificationItem(
        id: care,
        kind: NotificationKind.careReminder,
        title: 'Hora de cuidar dos cílios',
        body:
            'Faz $lashesDays dias. O ${iris.name} indica a manutenção a '
            'cada 21.',
        sentAt: careSent,
        placeSlug: iris.slug,
      ),
    ].map((item) => item.copyWith(read: read.contains(item.id))).toList();
  }
}
