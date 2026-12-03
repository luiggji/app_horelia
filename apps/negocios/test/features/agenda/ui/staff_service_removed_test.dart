import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/agenda_presenter.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/agenda_fixtures.dart';
import '../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

/// The mark of spec 009 (T080, FR-023): an appointment whose service the
/// professional stopped doing reads "Não faz mais este serviço", for the
/// salon to decide.
void main() {
  final flagged = agendaJson(
    entries: [
      {
        'type': 'appointment',
        'appointment_id': apptId,
        'item_id': '44444444-4444-4444-8444-000000000001',
        'staff_member_id': ana,
        'starts_at': '2026-11-27T18:00:00Z',
        'ends_at': '2026-11-27T18:45:00Z',
        'service_name': 'Escova modelada',
        'variant_name': null,
        'addon_names': <String>[],
        'client': {'name': 'Maria Souza', 'whatsapp_e164': null},
        'status': 'confirmed',
        'attendance': 'confirmed',
        'note': null,
        'flags': ['late_reschedule', 'staff_service_removed'],
      },
    ],
  );

  test('the mapper reads the mark, which asks for a decision', () {
    expect(SalonAgendaMapper.flagsOf(['staff_service_removed']), {
      AppointmentFlag.staffServiceRemoved,
    });
    expect(AppointmentFlag.staffServiceRemoved.needsAttention, isTrue);
  });

  test('the presenter writes it before what only happened', () {
    final agenda = agendaOf(flagged);
    final presenter = AgendaPresenter(l10n, agenda);
    expect(
      presenter.markLabel(AppointmentFlag.staffServiceRemoved),
      'Não faz mais este serviço',
    );
    final marks = presenter.marks(
      agenda.appointments.single.flags,
      AppointmentStatus.confirmed,
    );
    expect(marks.map((mark) => mark.label), [
      l10n.markStaffServiceRemoved,
      l10n.markLateReschedule,
    ]);
    expect(marks.first.attention, isTrue);
  });

  testWidgets('the agenda shows the mark on the piece', (tester) async {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
    await setUpApp();
    final repository = _MockRepository();
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async => Success(agendaOf(flagged)));
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(repository);
    useScreen(tester, wideScreen);
    await tester.pumpApp(const AgendaPage(establishmentId: DemoIds.belaFlor));
    await tester.settle();
    expect(find.text(l10n.markStaffServiceRemoved), findsWidgets);
  });
}
