import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';

import '../../../helpers/test_app.dart';

T _value<T>(Result<T> result) => (result as Success<T>).value;

// The demonstration books on the agenda of the demonstration, through the
// real repositories (Friday 27 November 2026, 14:20 in São Paulo).
void main() {
  late SalonBookingRepository repository;
  late BookingCatalog catalog;
  late BookableService service;
  late String clientId;

  setUp(() async {
    await setUpApp();
    repository = getIt<SalonBookingRepository>();
    catalog = _value(await repository.catalog(DemoIds.belaFlor));
    service = catalog.services.firstWhere(
      (s) =>
          s.variants.isEmpty &&
          s.activeStaff.any((person) => person.id == DemoIds.carla),
    );
    clientId = _value(
      await getIt<ClientsRepository>().list(
        DemoIds.belaFlor,
        query: 'dona cida',
      ),
    ).items.single.id;
  });

  BookingSubmission fitIn(
    SalonDate date,
    FitInTime time, {
    String? staff = DemoIds.carla,
    String request = 'r1',
  }) => BookingSubmission(
    establishmentId: DemoIds.belaFlor,
    clientId: clientId,
    lines: [BookingLine(service: service, staffMemberId: staff)],
    requestId: request,
    fitIn: FitInRequest(date: date, time: time),
  );

  test('the catalog of the owner of Studio Bela Flor', () {
    expect(catalog.canChooseNoPreference, isTrue);
    expect(catalog.services, isNotEmpty);
  });

  test('a free slot is booked and shows on the agenda', () async {
    final lines = [BookingLine(service: service)];
    final month = _value(
      await repository.month(DemoIds.belaFlor, lines, year: 2026, month: 12),
    );
    expect(month.levelOf(1), isNot(DayLevel.closed));
    expect(month.levelOf(6), DayLevel.closed);
    const day = SalonDate(2026, 12, 1);
    final slots = _value(await repository.slots(DemoIds.belaFlor, lines, day));
    expect(slots, isNotEmpty);
    final outcome = _value(
      await repository.submit(
        BookingSubmission(
          establishmentId: DemoIds.belaFlor,
          clientId: clientId,
          lines: lines,
          requestId: 'r1',
          startsAt: slots.first,
          staffNote: 'janela',
        ),
      ),
    );
    final appointment = (outcome as BookingDone).appointment;
    expect(appointment.source, BookingSource.establishment);
    expect(appointment.staffNote, 'janela');
    expect(appointment.client.hasApp, isFalse);
    // The services of the catalog come with their id (service_id).
    expect(appointment.services.single.serviceId, service.id);
    final agenda = _value(
      await getIt<SalonAgendaRepository>().agenda(
        establishmentId: DemoIds.belaFlor,
        from: day,
        view: AgendaView.day,
      ),
    );
    final entry = agenda.appointments.firstWhere(
      (e) => e.appointmentId == appointment.id,
    );
    expect(entry.source, BookingSource.establishment);
    expect(entry.hasApp, isFalse);
    // The same start again is no longer free.
    final again = await repository.submit(
      BookingSubmission(
        establishmentId: DemoIds.belaFlor,
        clientId: clientId,
        lines: [
          BookingLine(service: service, staffMemberId: entry.staffMemberId),
        ],
        requestId: 'r2',
        startsAt: slots.first,
      ),
    );
    expect(
      ((again as Failure).failure as ConflictFailure).code,
      ConflictCodes.slotUnavailable,
    );
    final nearest = _value(
      await repository.nearest(DemoIds.belaFlor, lines, slots.first),
    );
    expect(nearest, hasLength(3));
  });

  test('a fit-in before the hours asks, then books when confirmed', () async {
    const tuesday = SalonDate(2026, 12, 1);
    final asked = _value(
      await repository.submit(fitIn(tuesday, const FitInTime(7, 0))),
    );
    expect((asked as BookingNeedsConfirmation).staff.single.name, 'Carla');
    final confirmed = BookingSubmission(
      establishmentId: DemoIds.belaFlor,
      clientId: clientId,
      lines: fitIn(tuesday, const FitInTime(7, 0)).lines,
      requestId: 'r1',
      fitIn: const FitInRequest(
        date: tuesday,
        time: FitInTime(7, 0),
        confirmOutsideHours: true,
      ),
    );
    final done = _value(await repository.submit(confirmed));
    final appointment = (done as BookingDone).appointment;
    expect(appointment.fitIn, isTrue);
    expect(appointment.flags, contains(AppointmentFlag.outsideSchedule));
    // On top of it: what is in the way.
    final conflict = _value(
      await repository.submit(fitIn(tuesday, const FitInTime(7, 15))),
    );
    expect((conflict as BookingConflict).items.first.clientName, 'Dona Cida');
  });

  test('a closed day says so', () async {
    final asked = _value(
      await repository.submit(
        fitIn(const SalonDate(2026, 11, 29), const FitInTime(10, 0)),
      ),
    );
    expect((asked as BookingNeedsConfirmation).closedDay, isTrue);
  });

  test('the refusals of the fit-in', () async {
    Future<String?> code(BookingSubmission submission) async =>
        switch (await repository.submit(submission)) {
          Failure(failure: ConflictFailure(:final code)) => code,
          _ => null,
        };
    expect(
      await code(fitIn(const SalonDate(2026, 11, 27), const FitInTime(9, 0))),
      ConflictCodes.startInPast,
    );
    expect(
      await code(
        fitIn(
          const SalonDate(2026, 12, 1),
          const FitInTime(10, 0),
          staff: null,
        ),
      ),
      ConflictCodes.professionalRequired,
    );
  });

  test('the demonstration reschedules, and refuses what is gone', () async {
    final lines = [BookingLine(service: service, staffMemberId: DemoIds.carla)];
    const day = SalonDate(2026, 12, 2);
    final slots = _value(await repository.slots(DemoIds.belaFlor, lines, day));
    final booked = (_value(
      await repository.submit(
        BookingSubmission(
          establishmentId: DemoIds.belaFlor,
          clientId: clientId,
          lines: lines,
          requestId: 'r9',
          startsAt: slots.first,
        ),
      ),
    ) as BookingDone).appointment;
    final item = booked.services.single.itemId;
    final moves = [
      RescheduleMove(itemId: item, staffMemberId: DemoIds.anaPaula),
    ];
    final month = _value(
      await repository.rescheduleMonth(booked.id, moves, year: 2026, month: 12),
    );
    expect(month.levelOf(2), isNot(DayLevel.closed));
    final free = _value(
      await repository.rescheduleSlots(
        booked.id,
        moves,
        const SalonDate(2026, 12, 3),
      ),
    );
    expect(free, isNotEmpty);
    final moved = (_value(
      await repository.reschedule(
        RescheduleSubmission(
          appointmentId: booked.id,
          moves: moves,
          startsAt: free.first,
        ),
      ),
    ) as BookingDone).appointment;
    expect(moved.startsAt, free.first);
    expect(moved.services.single.staffMemberId, DemoIds.anaPaula);
    expect(
      moved.history.map((item) => item.action),
      contains(HistoryAction.rescheduledByEstablishment),
    );
    // A fit-in before the hours asks; none of the time nor the day is
    // empty: refusals.
    final asked = _value(
      await repository.reschedule(
        RescheduleSubmission(
          appointmentId: booked.id,
          moves: moves,
          fitIn: const FitInRequest(
            date: SalonDate(2026, 12, 3),
            time: FitInTime(6, 0),
          ),
        ),
      ),
    );
    expect((asked as BookingNeedsConfirmation).staff.single.name, 'Ana Paula');
    final past = await repository.reschedule(
      RescheduleSubmission(
        appointmentId: booked.id,
        moves: moves,
        fitIn: const FitInRequest(
          date: SalonDate(2026, 11, 27),
          time: FitInTime(8, 0),
        ),
      ),
    );
    expect(
      ((past as Failure).failure as ConflictFailure).code,
      ConflictCodes.startInPast,
    );
  });
}
