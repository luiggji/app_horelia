// Spec 008, E61 (US-081, US-082; FR-006, FR-007, FR-010, FR-011, FR-015,
// FR-016), in Chrome with `flutter drive`, against the local stack only.
//
//   The front desk of Studio Bela Flor opens "Marcar" on a Saturday, makes a
//   new record ("Cliente nova") for Dona Cida (a name and a phone of this
//   run, so it never meets the record of the seed nor one of a run before),
//   chooses a manicure with Carla, a fit-in at 8:30 (before her Saturday,
//   which starts at 9:00), writes a note for the team and confirms "Marcar
//   mesmo assim". On the agenda the time reads "Encaixe" and "Sem app".
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bela_flor.dart';
import 'support/bridge.dart';
import 'support/salon.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E61: a new client without the app, a fit-in at 8:30 on Saturday',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      final saturday = await freeDay(
        staffId: carlaId,
        serviceId: manicureId,
        fromDays: Window008.e61,
        saturday: true,
      );
      final mark = runMark();
      final name = 'Dona Cida $mark';
      final phone = newPhoneDigits();
      final note = 'Traz o próprio esmalte $mark';

      await bootstrap(AppFlavor.dev);
      await signIn(tester, belaFlorOwnerEmail);

      go(tester, '/e/$belaFlor/book?date=$saturday&staff=$carlaId');
      // "Cliente nova", once the list of the salon is in: the name and the
      // phone with WhatsApp.
      await waitFor(tester, find.text(liviaName));
      await tap(tester, button(l10n.bookNewClient));
      await type(tester, input(l10n.bookNewClientName), name);
      await type(tester, input(l10n.bookNewClientPhone), phone);
      await tap(tester, button(l10n.bookNewClientCreate));
      final record = await _waitRecord(name);
      await waitFor(tester, button(l10n.bookContinue));
      await continueBooking(tester);

      await chooseService(tester, manicureName, carlaName);
      // The fit-in: before her Saturday starts.
      await tap(tester, find.text(l10n.bookFitIn).first);
      await type(tester, input(l10n.bookFitInStart), '08:30');
      await continueBooking(tester);
      await type(tester, input(l10n.bookStaffNote), note);
      await tap(tester, button(l10n.bookAction).last);
      // Outside her hours: the confirmation names Carla.
      await waitFor(tester, find.text(l10n.bookOutsideHours(carlaName)));
      await tap(tester, button(l10n.bookConfirmYes));
      await waitFor(tester, find.textContaining(l10n.detailBookedBySalon));

      final booked = await latestOf(record);
      expect(booked['status'], 'confirmed');
      expect(booked['source'], 'establishment');
      expect(booked['fit_in'], isTrue);
      expect(booked['staff_note'], note);
      expect(
        await Bridge.value('''
          select to_char(a.starts_at at time zone '$zone', 'YYYY-MM-DD HH24:MI')
          from public.appointments a where a.id = '${booked['id']}'
        '''),
        '$saturday 08:30',
      );
      final marks = await agendaMarks(
        tester,
        appointmentId: '${booked['id']}',
        day: saturday,
        staffId: carlaId,
      );
      expect(marks, containsAll([l10n.agendaFitIn, l10n.clientNoApp]));
    },
  );
}

/// Waits for the record named [name] at Bela Flor, made by "Criar ficha".
Future<String> _waitRecord(String name) async {
  final deadline = DateTime.now().add(const Duration(seconds: 30));
  while (true) {
    final id = await Bridge.value('''
      select c.id from public.clients c
      where c.establishment_id = '$belaFlor' and c.full_name = ${_text(name)}
    ''');
    if (id != null) return '$id';
    if (DateTime.now().isAfter(deadline)) {
      throw TestFailure('no record named $name');
    }
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }
}

String _text(String value) => "'${value.replaceAll("'", "''")}'";
