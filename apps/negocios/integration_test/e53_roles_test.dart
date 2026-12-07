// Spec 009, E53 (US-096; FR-005, FR-006, FR-008, FR-029, FR-047, FR-052),
// in Chrome with `flutter drive`, against the local stack only.
//
//   1. The manager of Studio Lírio (009 seed) opens the services: she reads
//      them, marked "Só consulta", without "Criar serviço" nor the menu of
//      each one; the form of a new service by its link sends her back with
//      "Só a dona muda os serviços"; the database refuses her a pause.
//   2. She launches a day off for Ana on a free day, and it is saved with
//      her as the author (choice 1 of the owner).
//   3. The owner of Espaço Hortênsia (Salão B) opens the screens of Lírio by
//      their links: none shows anything of Lírio, the lists and the rules
//      say "não encontrada" with the way to her salons (rule 15, FR-052),
//      and the database refuses her the reads.
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart';

const String _managerId = '5eed0009-0000-4000-8000-000000000002';
const String _otherOwnerId = '5eed0009-0000-4000-8000-000000000004';

/// "05/12/2026" for `2026-12-05`.
String _typed(String day) {
  final [year, month, date] = day.split('-');
  return '$date/$month/$year';
}

/// Expects [call] as [profileId] to be refused by the database with [code].
Future<void> _refused(String profileId, String call, String code) async {
  try {
    await callAs(profileId, call);
    // The bridge answers a statement the database refused as a StateError.
    // ignore: avoid_catching_errors
  } on StateError catch (error) {
    expect('$error', contains(code));
    return;
  }
  fail('$call was accepted for $profileId');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E53: the manager only reads services and launches a day off; '
    'another salon opens nothing',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      // A day of Ana's agenda with nothing, from 12 days on.
      final day =
          '${await Bridge.value('''
        select min(x.day)::text
        from generate_series(
          private.local_date(now(), '$zone') + 12,
          private.local_date(now(), '$zone') + 60,
          interval '1 day'
        ) as g (at)
        cross join lateral (select g.at::date as day) as x
        where not exists (
          select 1 from public.agenda_blocks b
          where b.staff_member_id = '$ana' and b.active
            and b.period && tstzrange(
              private.local_day_start(x.day, '$zone'),
              private.local_day_start(x.day + 1, '$zone'), '[)')
        )
      ''')}';
      final reason = 'Folga e2e ${runMark()}';

      await bootstrap(AppFlavor.dev);
      await signIn(tester, managerEmail);

      // 1. The services only to read.
      go(tester, '/e/$lirio/services');
      await waitFor(tester, find.text('Corte feminino'));
      expect(find.text(l10n.readOnlyBadge), findsWidgets);
      expect(find.text(l10n.servicesCreate), findsNothing);
      expect(
        find.byTooltip(l10n.servicesActions('Corte feminino')),
        findsNothing,
      );
      go(tester, '/e/$lirio/services/new');
      await waitFor(tester, find.text(l10n.serviceOnlyOwner));
      await _refused(
        _managerId,
        "public.set_service_status('$corte', 'paused')",
        'forbidden',
      );

      // 2. A day off for Ana.
      go(tester, '/e/$lirio/time-off');
      await tap(tester, find.text(l10n.timeOffAdd).first);
      final panel = find.byType(HSidePanel);
      await waitFor(tester, panel);
      await tap(
        tester,
        find.descendant(of: panel, matching: find.widgetWithText(HChip, 'Ana')),
      );
      await tap(
        tester,
        find.descendant(
          of: panel,
          matching: find.text(l10n.timeOffKindName('dayOff')),
        ),
      );
      await type(tester, input(l10n.timeOffFrom), _typed(day));
      await type(tester, input(l10n.timeOffTo), _typed(day));
      await type(tester, input(l10n.timeOffReason), reason);
      await tap(
        tester,
        find.descendant(of: panel, matching: find.text(l10n.timeOffSave)).last,
      );
      await toast(tester, l10n.timeOffSavedToast);
      final saved = (await Bridge.rows('''
        select t.kind::text as kind, t.created_by::text as author,
          private.local_date(t.starts_at, '$zone')::text as day
        from public.staff_time_off t
        where t.staff_member_id = '$ana' and t.reason = '$reason'
          and t.deleted_at is null
      ''')).single;
      expect(saved['kind'], 'day_off');
      expect(saved['author'], _managerId);
      expect(saved['day'], day);

      // 3. The owner of another salon, by the links of Lírio.
      await signOut(tester);
      await signIn(tester, otherOwnerEmail);
      // The lists and the rules say "não encontrada" with the way to her
      // salons; a service or a professional by its id, its own state.
      for (final (path, notFound) in [
        ('services', true),
        ('team', true),
        ('hours', true),
        ('time-off', true),
        ('rules', true),
        ('services/$corte', false),
        ('team/$livia', false),
      ]) {
        go(tester, '/e/$lirio/$path');
        await waitFor(tester, find.byType(HStateView));
        if (notFound) {
          expect(find.text(l10n.notFoundTitle), findsOneWidget, reason: path);
          expect(find.text(l10n.notFoundAction), findsOneWidget, reason: path);
        }
        for (final text in [
          'Studio Lírio',
          'Corte feminino',
          'Escova modelada',
          'Lívia',
          'Ana',
        ]) {
          expect(find.text(text), findsNothing, reason: '$path shows "$text"');
        }
      }
      for (final call in [
        "public.get_salon_services('$lirio')",
        "public.get_salon_team('$lirio')",
        "public.get_salon_schedule('$lirio')",
        "public.get_booking_rules('$lirio')",
      ]) {
        await _refused(_otherOwnerId, call, 'not_found');
      }
    },
  );
}
