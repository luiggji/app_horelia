import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/push/data/push_text.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../helpers/pump_app.dart';

PushMessage reminder({
  DateTime? startsAt,
  bool ask = true,
  String zone = 'America/Sao_Paulo',
  PushKind kind = PushKind.appointmentReminder,
}) {
  final start = startsAt ?? DateTime.utc(2026, 12, 5, 12);
  return PushMessage(
    notificationId: 'n-1',
    kind: kind,
    deviceId: 'd-1',
    establishmentName: 'Studio Bela Flor',
    timezone: zone,
    expiresAt: start,
    startsAt: start,
    appointmentId: 'a-1',
    askAttendance: ask,
  );
}

PushText at(DateTime nowUtc) => PushText(l10n, clock: FixedClock(nowUtc));

void main() {
  group('PushText', () {
    // Saturday, 5/12/2026, 9:00 in São Paulo.
    final start = DateTime.utc(2026, 12, 5, 12);

    test('the reminder of tomorrow asks "Você vem?"', () {
      final text = at(DateTime.utc(2026, 12, 4, 15)).of(reminder());
      expect(text.title, 'Lembrete: amanhã às 09:00 · Studio Bela Flor');
      expect(text.body, 'Você vem? Toque para confirmar.');
    });

    test('a confirmed presence only invites to see the details', () {
      final text = at(DateTime.utc(2026, 12, 5, 10)).of(reminder(ask: false));
      expect(text.title, 'Lembrete: hoje às 09:00 · Studio Bela Flor');
      expect(text.body, 'Toque para ver os detalhes.');
    });

    test('further ahead, the weekday with the date', () {
      final text = at(DateTime.utc(2026, 12, 2, 15)).of(reminder());
      expect(text.title, 'Lembrete: sábado, 5/12 às 09:00 · Studio Bela Flor');
    });

    test('the cancellation by the place', () {
      final text = at(DateTime.utc(2026, 12, 4, 15))
          .of(reminder(kind: PushKind.appointmentCancelled));
      expect(
        text.title,
        'Horário cancelado: amanhã às 09:00 · Studio Bela Flor',
      );
      expect(text.body, 'Toque para escolher outro horário.');
    });

    test('the time the salon booked, in the zone of the place', () {
      final text = at(DateTime.utc(2026, 12, 4, 15))
          .of(reminder(kind: PushKind.appointmentBookedByEstablishment));
      expect(
        text.title,
        'Horário marcado pelo salão: amanhã às 09:00 · Studio Bela Flor',
      );
      expect(text.body, 'Toque para ver os detalhes.');
    });

    test('the time the salon moved, with the new time', () {
      final text = at(DateTime.utc(2026, 12, 4, 15)).of(
        reminder(
          kind: PushKind.appointmentRescheduledByEstablishment,
          zone: 'America/Manaus',
        ),
      );
      expect(
        text.title,
        'Seu horário mudou: amanhã às 08:00 · Studio Bela Flor',
      );
      expect(text.body, 'Toque para ver o novo horário.');
    });

    test('the request to join the history, without the counts', () {
      final text = at(DateTime.utc(2026, 12, 4, 15)).of(
        PushMessage(
          notificationId: 'n-4',
          kind: PushKind.clientMergeRequest,
          deviceId: 'd-1',
          establishmentName: 'Studio Bela Flor',
          timezone: 'America/Sao_Paulo',
          expiresAt: DateTime.utc(2026, 12, 11, 15),
          mergeRequestId: 'm-1',
        ),
      );
      expect(text.title, 'Juntar o seu histórico');
      expect(
        text.body,
        'Studio Bela Flor quer juntar o seu histórico de lá à sua conta. '
        'Toque para responder.',
      );
    });

    test('the invitation to review, without the service', () {
      final text = at(DateTime.utc(2026, 12, 2, 15)).of(
        PushMessage(
          notificationId: 'n-3',
          kind: PushKind.reviewInvitation,
          deviceId: 'd-1',
          establishmentName: 'Studio Bela Flor',
          timezone: 'America/Sao_Paulo',
          expiresAt: DateTime.utc(2026, 12, 30, 3),
          appointmentId: 'a-1',
        ),
      );
      expect(text.title, 'Como foi?');
      expect(text.body, 'Studio Bela Flor: como foi o seu atendimento?');
    });

    test('the open time of the waiting list', () {
      final text = at(DateTime.utc(2026, 12, 2, 15)).of(
        PushMessage(
          notificationId: 'n-2',
          kind: PushKind.waitlistOpening,
          deviceId: 'd-1',
          establishmentName: 'Studio Bela Flor',
          timezone: 'America/Sao_Paulo',
          expiresAt: DateTime.utc(2026, 12, 6, 3),
          localDate: (year: 2026, month: 12, day: 5),
          periodLabel: 'de manhã',
        ),
      );
      expect(
        text.title,
        'Abriu uma vaga: sábado, 5/12, de manhã · Studio Bela Flor',
      );
      expect(text.body, 'Quem confirmar primeiro fica com ela.');
    });

    test('the day is the one when it shows, past midnight in the place', () {
      final message = reminder(startsAt: DateTime.utc(2026, 12, 5, 12));
      // Arrived on Thursday 23:50, shown on Friday 00:10 in São Paulo.
      expect(
        at(DateTime.utc(2026, 12, 5, 2, 50)).of(message).title,
        contains('amanhã'),
      );
      expect(
        at(DateTime.utc(2026, 12, 5, 3, 10)).of(message).title,
        contains('hoje'),
      );
    });

    test('the zone of the place, not the one of the phone', () {
      // 23:30 in Manaus is 00:30 of the next day in São Paulo.
      final message = reminder(
        startsAt: DateTime.utc(2026, 12, 6, 3, 30),
        zone: 'America/Manaus',
      );
      final text = at(DateTime.utc(2026, 12, 5, 12)).of(message);
      expect(text.title, 'Lembrete: hoje às 23:30 · Studio Bela Flor');
    });

    test('a change of the clock does not move the day (Santiago)', () {
      // Chile moves to summer time on the first Sunday of September 2026.
      final message = reminder(
        startsAt: DateTime.utc(2026, 9, 7, 13),
        zone: 'America/Santiago',
      );
      final text = at(DateTime.utc(2026, 9, 6, 12)).of(message);
      expect(text.title, 'Lembrete: amanhã às 10:00 · Studio Bela Flor');
    });

    test('"Você vem?" only with ask_attendance', () {
      expect(
        at(start).of(reminder(ask: false)).body,
        isNot(contains('Você vem?')),
      );
    });
  });
}
