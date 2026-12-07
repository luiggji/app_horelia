// Spec 009, E50 (US-090; FR-002, FR-005, FR-010, FR-012 to FR-014), in
// Chrome with `flutter drive`, against the local stack only. The owner of
// Studio Lírio (009 seed):
//
//   1. creates a service ("Criar serviço": niche, kind, name, price,
//      duration, who does it) and it is saved as she typed;
//   2. raises the price of "Manicure em gel", which has a time booked: the
//      sheet "O que muda" counts the times that keep the old price, she
//      confirms, the service has the new price and the booked time keeps
//      the price of when it was booked;
//   3. pauses "Escova modelada", which has a time booked: the sheet lists
//      the time, she confirms, the time stays booked and the agenda marks
//      it "Serviço fora do ar".
//
// The times are booked by the bridge before the screens, so the scenario
// does not depend on what the seed or a run before left.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart';

/// "75,00" for 7500 cents, as the price field shows it.
String _priceText(int cents) =>
    '${cents ~/ 100},${(cents % 100).toString().padLeft(2, '0')}';

Future<int> _int(String select) async =>
    int.parse('${await Bridge.value(select)}');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E50: the owner creates, reprices and pauses services',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
      // The niche, the kind and who does it are found by what the screen
      // reader says. Released inside the test, as the binding checks.
      final semantics = tester.ensureSemantics();
      try {
        await _run(tester);
      } finally {
        semantics.dispose();
      }
    },
  );
}

Future<void> _run(WidgetTester tester) async {
  // Both services on sale, each with a time booked ahead.
  await Bridge.sql('''
        update public.services set status = 'active'
        where id in ('$escova', '$manicureGel')
      ''');
  final pausedTime = await book(serviceId: escova, staffId: ana);
  final repricedTime = await book(serviceId: manicureGel, staffId: paula);
  final oldPrice = await _int(
    "select price_cents from public.services where id = '$manicureGel'",
  );
  final newPrice = oldPrice + 500;
  final booked = await _int('''
        select count(distinct a.id) from public.appointments a
        join public.appointment_items i on i.appointment_id = a.id
        where i.service_id = '$manicureGel' and a.status = 'confirmed'
          and a.starts_at > now()
      ''');
  final kind =
      '${await Bridge.value('''
        select t.name from public.service_types t
        join public.niches n on n.id = t.niche_id
        where n.name = 'Cabelo' and t.active
        order by t.position limit 1
      ''')}';
  final name = 'Hidratação e2e ${runMark()}';

  await bootstrap(AppFlavor.dev);
  await signIn(tester, ownerEmail);

  // 1. A new service, from the list.
  go(tester, '/e/$lirio/services');
  await waitFor(tester, find.text('Corte feminino'));
  await tap(tester, find.text(l10n.servicesCreate));
  await waitFor(tester, find.text(l10n.serviceNewTitle));
  await tap(tester, find.bySemanticsLabel(l10n.serviceNiche));
  await tap(tester, find.text('Cabelo').last);
  await tap(tester, find.bySemanticsLabel(l10n.serviceType));
  await tap(tester, find.text(kind).last);
  await type(tester, input(l10n.serviceName), name);
  await type(tester, input(l10n.servicePrice), '80');
  await type(tester, input(l10n.serviceDuration), '45');
  await tap(tester, find.bySemanticsLabel('Ana'));
  await tap(tester, find.text(l10n.serviceSave));
  await toast(tester, l10n.serviceCreatedToast(name));
  final created = (await Bridge.rows('''
        select s.price_cents, s.duration_minutes, s.status::text as status,
          array(select ss.staff_member_id::text from public.staff_services ss
                where ss.service_id = s.id) as staff
        from public.services s
        where s.establishment_id = '$lirio' and s.name = '$name'
      ''')).single;
  expect(created['price_cents'], 8000);
  expect(created['duration_minutes'], 45);
  expect(created['status'], 'active');
  expect(created['staff'], [ana]);

  // 2. A new price for a service with a time booked: the preview, then
  // the old price stays on the time.
  go(tester, '/e/$lirio/services/$manicureGel');
  await waitFor(tester, find.text(_priceText(oldPrice)));
  await type(tester, input(l10n.servicePrice), _priceText(newPrice));
  await tap(tester, find.text(l10n.serviceSave));
  await waitFor(tester, find.text(l10n.servicePriceChangePreview(booked)));
  await tap(tester, button(l10n.servicePriceSaveConfirm).last);
  await toast(tester, l10n.serviceSavedToast);
  expect(
    await _int(
      "select price_cents from public.services where id = '$manicureGel'",
    ),
    newPrice,
  );
  expect(
    await _int('''
          select i.price_cents from public.appointment_items i
          where i.appointment_id = '$repricedTime'
        '''),
    oldPrice,
  );
  expect(await statusOf(repricedTime), 'confirmed');

  // 3. Pausing a service with a time booked: the sheet lists it, the
  // time stays, the agenda marks it.
  go(tester, '/e/$lirio/services');
  await waitFor(tester, find.text('Escova modelada'));
  await tap(tester, find.byTooltip(l10n.servicesActions('Escova modelada')));
  await tap(tester, find.text(l10n.servicesPause));
  await waitFor(tester, find.text(l10n.servicePauseTitle('Escova modelada')));
  expect(find.text(clientName), findsWidgets);
  await tap(tester, button(l10n.servicePauseConfirm).last);
  await waitFor(tester, find.text(l10n.servicePausedTitle('Escova modelada')));
  await tap(tester, button(l10n.previewClose).last);
  await waitFor(tester, find.text(l10n.servicesPaused));
  expect(
    await Bridge.value(
      "select status::text from public.services where id = '$escova'",
    ),
    'paused',
  );
  expect(await statusOf(pausedTime), 'confirmed');
  await expectAgendaMark(
    tester,
    appointmentId: pausedTime,
    staffId: ana,
    mark: l10n.markServiceUnavailable,
  );

  // Back on sale for the scenarios after this one.
  await Bridge.sql(
    "update public.services set status = 'active' where id = '$escova'",
  );
}
