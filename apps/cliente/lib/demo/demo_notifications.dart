import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_merge_requests.dart';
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
/// CLI-51: two of today that were not read and three of the last days, plus
/// the three of spec 008 (a time booked and then moved by Ateliê Íris, and
/// the request of Studio Bela Flor to join her history), already read.
/// Their times are relative to "now", so they never look old. Never real
/// data.
abstract final class DemoNotifications {
  /// The day of an appointment more than a day ahead, as a notice says it.
  static const List<String> _weekdays = [
    'segunda',
    'terça',
    'quarta',
    'quinta',
    'sexta',
    'sábado',
    'domingo',
  ];

  static const String confirmed = 'notification-confirmed';
  static const String waitlist = 'notification-waitlist';
  static const String reviewInvitation = 'notification-review-invitation';
  static const String reminder = 'notification-reminder';
  static const String care = 'notification-care';
  static const String bookedBySalon = 'notification-booked-by-salon';
  static const String movedBySalon = 'notification-moved-by-salon';
  static const String mergeRequest = 'notification-merge-request';

  /// The ones of the last days, already read.
  static const Set<String> readFromTheStart = {
    reviewInvitation,
    reminder,
    care,
    bookedBySalon,
    movedBySalon,
    mergeRequest,
  };

  /// The day of the week as a notice of spec 008 says it.
  static const List<String> _longWeekdays = [
    'segunda-feira',
    'terça-feira',
    'quarta-feira',
    'quinta-feira',
    'sexta-feira',
    'sábado',
    'domingo',
  ];

  static const List<String> _months = [
    'janeiro',
    'fevereiro',
    'março',
    'abril',
    'maio',
    'junho',
    'julho',
    'agosto',
    'setembro',
    'outubro',
    'novembro',
    'dezembro',
  ];

  /// "quinta-feira, 3 de dezembro, às 14:30".
  static String _when(ZonedDateTime at) =>
      '${_longWeekdays[at.weekday - 1]}, ${at.day} de ${_months[at.month - 1]}'
      ', às ${at.hour.toString().padLeft(2, '0')}:'
      '${at.minute.toString().padLeft(2, '0')}';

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
    // The confirmed appointment is the one of Início, with its day and time.
    final next = DemoAppointments.nextStart(now);
    final nextDays = DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    final nextDay = switch (nextDays) {
      0 => 'hoje',
      1 => 'amanhã',
      _ => _weekdays[next.weekday - 1],
    };
    final nextTime =
        '${next.hour.toString().padLeft(2, '0')}:'
        '${next.minute.toString().padLeft(2, '0')}';
    const studio = DemoPlaces.studioBelaFlor;
    const dalia = DemoPlaces.espacoDalia;
    const iris = DemoPlaces.atelieIris;
    // The reminder and the review ask about the past blow-dry at Dália; the
    // care reminder counts the days since the past lashes at Íris.
    final blowDry = DemoAppointments.pastDaliaBlowDryStart(now);
    final careSent = daysAgo(4, 10);
    final lashes = DemoAppointments.pastLashesStart(now);
    // The brows of Ateliê Íris (spec 008): first booked a day earlier, at
    // 15:00, then moved to the time they have.
    final brows = DemoAppointments.browsStart(now);
    final browsBefore = ZonedDateTime.local(
      brows.zone,
      brows.year,
      brows.month,
      brows.day - 1,
      15,
    );
    final merge = DemoMergeRequests.belaFlor(now).expiresAt;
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
          body: 'Manicure em gel, $nextDay, às $nextTime · ${studio.name}.',
          sentAt: today.add(const Duration(minutes: -10)),
          appointmentId: DemoAppointments.nextId,
          placeSlug: studio.slug,
        ),
        NotificationItem(
          id: waitlist,
          kind: NotificationKind.waitlistOpening,
          title: 'Abriu uma vaga',
          body:
              'Abriu uma vaga: amanhã, às 10:00 · ${dalia.name}. Quem '
              'confirmar primeiro fica com ela.',
          sentAt: today.add(const Duration(hours: -1)),
          placeSlug: dalia.slug,
        ),
        NotificationItem(
          id: reviewInvitation,
          kind: NotificationKind.reviewInvitation,
          title: 'Como foi?',
          body: 'Conte como foi: escova modelada · ${dalia.name}.',
          sentAt: blowDry.add(const Duration(hours: 2, minutes: 30)),
          placeSlug: dalia.slug,
          // The invitation opens the review of that visit (avisos.md).
          appointmentId: DemoAppointments.pastDaliaBlowDryId,
        ),
        NotificationItem(
          id: reminder,
          kind: NotificationKind.appointmentReminder,
          title: 'Lembrete do seu horário',
          body: 'Escova modelada, amanhã, às 16:00 · ${dalia.name}.',
          sentAt: blowDry.plusDays(-1),
          placeSlug: dalia.slug,
        ),
        NotificationItem(
          id: care,
          kind: NotificationKind.careReminder,
          title: 'Hora de cuidar dos cílios',
          body:
              'Faz $lashesDays dias. ${iris.name} indica a manutenção a '
              'cada 21.',
          sentAt: careSent,
          placeSlug: iris.slug,
        ),
        // Spec 008: Ateliê Íris booked the brows for her, then moved them
        // a day later; the times are the ones of the appointment.
        NotificationItem(
          id: movedBySalon,
          kind: NotificationKind.appointmentRescheduledByEstablishment,
          title: 'Seu horário mudou',
          body:
              '${iris.name} mudou o seu horário para ${_when(brows)}, com '
              'Íris Nogueira. Antes era ${_when(browsBefore)}.',
          sentAt: daysAgo(2, 11),
          placeSlug: iris.slug,
          appointmentId: DemoAppointments.browsId,
        ),
        NotificationItem(
          id: bookedBySalon,
          kind: NotificationKind.appointmentBookedByEstablishment,
          title: 'Horário marcado pelo salão',
          body:
              '${iris.name} marcou um horário para você: Design de '
              'sobrancelhas com Íris Nogueira, ${_when(browsBefore)}.',
          sentAt: daysAgo(3, 18, 10),
          placeSlug: iris.slug,
          appointmentId: DemoAppointments.browsId,
        ),
        NotificationItem(
          id: mergeRequest,
          kind: NotificationKind.clientMergeRequest,
          title: 'Juntar o seu histórico',
          body:
              '${studio.name} quer juntar à sua conta o histórico que '
              'registrou para você: ${DemoMergeRequests.completed} '
              'atendimentos e ${DemoMergeRequests.upcoming} horário marcado. '
              'Você decide até ${merge.day} de ${_months[merge.month - 1]}.',
          sentAt: daysAgo(1, 9),
          placeSlug: studio.slug,
          mergeRequestId: DemoMergeRequests.belaFlorId,
        ),
      ].map((item) => item.copyWith(read: read.contains(item.id))).toList()
      ..sort((a, b) => b.sentAt.compareTo(a.sentAt));
  }
}
