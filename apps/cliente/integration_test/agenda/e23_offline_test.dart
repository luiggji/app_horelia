// Spec 005, E23 (US-041; WORKFLOW 4.5 "Falha da ação"): without internet on
// the review, "Confirmar agendamento" books nothing and keeps every choice;
// with the internet back, the same review books. Without internet the
// review says so ("Você está sem conexão.", the alert of every action of the
// agenda, `actionFailureNotice`), not "Não foi possível agendar.", which is
// the lead of the other failures.
import 'package:flutter_test/flutter_test.dart';
import 'package:patrol/patrol.dart';

import '../support/agenda.dart';
import '../support/app.dart';
import '../support/bridge.dart';
import '../support/entry.dart';

void main() {
  patrolTest(
    'E23: confirming without internet books nothing',
    config: e2eConfig,
    ($) async {
      final person = TestPerson(email: newEmail(), name: 'Fabi Vinte Teste');
      final day = (await freeDays(fromDays: AgendaWindow.e23, count: 1)).single;

      await startApp($);
      await createAccount($, person);
      await startBooking($);
      await chooseMarina($);
      await pickDay($, day);
      final time = await pickFirstTime($);
      await continueToReview($);

      await goOffline($);
      try {
        await $(l10n.bookingConfirm).tap();
        await $(alertPart(l10n.errorOfflineTitle)).waitUntilVisible();
        await $(alertPart(l10n.errorOfflineMessage)).waitUntilVisible();
        // Still the review, with the same choices.
        expect($(l10n.bookingReviewTitle), findsOneWidget);
        expect(find.textContaining(haircutName), findsWidgets);
        expect(find.textContaining(time), findsWidgets);
      } finally {
        await goOnline($);
      }
      expect(
        await Bridge.value('''
        select count(*) from public.appointments a
        join auth.users u on u.id = a.client_profile_id
        where u.email = ${sqlText(person.email)}
      '''),
        0,
      );

      await confirmBooking($);
      expect((await latestAppointment(person.email))['status'], 'confirmed');
    },
  );
}
