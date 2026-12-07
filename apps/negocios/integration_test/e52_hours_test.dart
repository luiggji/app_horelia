// Spec 009, E52 (US-092; FR-025, FR-027, FR-028, FR-030), in Chrome with
// `flutter drive`, against the local stack only. The owner of Studio Lírio
// (009 seed), with a time booked on a Saturday afternoon with Lívia:
//
//   1. closes the Saturday earlier (08:00 to 14:00): the sheet "O que muda"
//      shows the schedules that will be cut to fit, she confirms, the hours
//      and the schedules change, and the time stays booked;
//   2. the agenda marks that time "Fora da jornada";
//   3. a closure ("recesso") on that Saturday is refused with the list of
//      the times in the way, and nothing is closed.
//
// Before and after, the bridge puts the Saturday of the salon and of each
// schedule back to 08:00 to 18:00 (the 009 seed), so the scenario runs on a
// stack that ran it before.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_negocios/app/bootstrap.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:integration_test/integration_test.dart';

import 'support/bridge.dart';
import 'support/salon.dart';

/// The Saturday of Lírio and of every schedule of its team as the seed
/// writes them, 08:00 to 18:00.
Future<void> _resetSaturday() => Bridge.sql('''
  delete from public.business_hours
  where establishment_id = '$lirio' and weekday = 6;
  insert into public.business_hours (establishment_id, weekday, starts_at, ends_at)
  values ('$lirio', 6, '08:00', '18:00');
  delete from public.work_schedules
  where establishment_id = '$lirio' and weekday = 6;
  insert into public.work_schedules (establishment_id, staff_member_id, weekday, starts_at, ends_at)
  select s.establishment_id, s.id, 6, '08:00', '18:00'
  from public.staff_members s
  where s.establishment_id = '$lirio' and s.active;
''');

/// The box of a time of the week ("Fim do 1º horário de sábado").
Finder _time(String label) => find.descendant(
  of: find.byWidgetPredicate(
    (w) => w is ScheduleTimeField && w.semanticLabel == label,
  ),
  matching: find.byType(TextField),
);

/// "05/12/2026" for `2026-12-05`.
String _typed(String day) {
  final [year, month, date] = day.split('-');
  return '$date/$month/$year';
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'E52: the owner closes the Saturday earlier; a closure is refused',
    timeout: const Timeout(Duration(minutes: 15)),
    (tester) async {
      // Typing goes to the test keyboard (see e24_e25_agenda_live_test.dart).
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);

      await _resetSaturday();
      // A Saturday time from 15:00 on: outside the new hours.
      final late = await book(
        serviceId: corte,
        staffId: livia,
        where:
            'extract(isodow from s.local_date) = 6 and '
            "(s.starts_at at time zone '$zone')::time >= '15:00'",
      );
      final day = await dayOf(late);

      await bootstrap(AppFlavor.dev);
      await signIn(tester, ownerEmail);

      // 1. The Saturday ends at 14:00: the schedules cut are shown first.
      go(tester, '/e/$lirio/hours');
      final saturdayEnd = _time(l10n.hoursRangeEnd('Sábado', 1));
      await waitFor(tester, saturdayEnd);
      await type(tester, saturdayEnd, '14:00');
      await waitFor(tester, find.text(l10n.hoursUnsaved));
      await tap(tester, find.text(l10n.hoursSave));
      await waitFor(tester, find.text(l10n.hoursSaveTitle));
      final trimmed = l10n.previewTrimmed('\u0000').split('\u0000').first;
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Text &&
              (w.data?.startsWith(trimmed) ?? false) &&
              w.data!.contains('Lívia'),
        ),
        findsOneWidget,
      );
      await tap(tester, button(l10n.hoursSaveConfirm).last);
      await waitGone(tester, find.text(l10n.hoursSaveTitle));
      await waitGone(tester, find.text(l10n.hoursUnsaved));
      expect(
        await Bridge.value('''
          select string_agg(to_char(starts_at, 'HH24:MI') || '-' ||
            to_char(ends_at, 'HH24:MI'), ',')
          from public.business_hours
          where establishment_id = '$lirio' and weekday = 6
        '''),
        '08:00-14:00',
      );
      expect(
        await Bridge.value('''
          select max(ends_at)::text from public.work_schedules
          where staff_member_id = '$livia' and weekday = 6
        '''),
        '14:00:00',
      );
      expect(await statusOf(late), 'confirmed');

      // 2. The time that stayed outside, marked on the agenda.
      await expectAgendaMark(
        tester,
        appointmentId: late,
        staffId: livia,
        mark: l10n.markOutsideSchedule,
      );

      // 3. A closure on that Saturday: refused, with the time in the way.
      go(tester, '/e/$lirio/hours');
      await tap(tester, find.text(l10n.hoursClosureAdd));
      final fields = find.descendant(
        of: find.byType(Dialog),
        matching: find.byType(TextField),
      );
      await waitFor(tester, fields);
      await type(tester, fields.at(0), 'Recesso e2e');
      await type(tester, fields.at(1), _typed(day));
      await type(tester, fields.at(2), _typed(day));
      await tap(tester, find.text(l10n.hoursClosureAdd).last);
      await waitFor(tester, find.text(l10n.hoursClosureRefusedTitle));
      expect(find.text(clientName), findsWidgets);
      await tap(tester, button(l10n.previewUnderstood).last);
      await waitGone(tester, find.text(l10n.hoursClosureRefusedTitle));
      expect(
        await Bridge.value('''
          select count(*) from public.establishment_closures c
          where c.establishment_id = '$lirio'
            and c.deleted_at is null
            and '$day'::date between c.starts_on and c.ends_on
        '''),
        0,
      );

      await _resetSaturday();
    },
  );
}
