import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/use_cases/submit_salon_booking.dart';

import '../booking_fixtures.dart';

void main() {
  group('BookingLine', () {
    test('length and price with the option and the add-ons', () {
      const line = BookingLine(
        service: coloracao,
        variantId: 'var-medio',
        addonIds: {'add-hidratacao'},
      );
      expect(line.needsVariant, isFalse);
      expect(line.duration, const Duration(minutes: 170));
      expect(line.price, const Money.fromCents(26000));
      expect(line.variant?.name, 'Médio');
      expect(line.addons.single.name, 'Hidratação');
    });

    test('a service with options needs one chosen', () {
      const line = BookingLine(service: coloracao);
      expect(line.needsVariant, isTrue);
      expect(line.duration, const Duration(hours: 2));
    });

    test('who does it, and changing it', () {
      final line = BookingLine(service: manicure, staffMemberId: juliana.id);
      expect(line.staffName, 'Juliana');
      final noPreference = line.copyWith(staffMemberId: () => null);
      expect(noPreference.staffMemberId, isNull);
      expect(noPreference.staffName, isNull);
      expect(line.copyWith(variantId: 'x').staffMemberId, juliana.id);
    });

    test('an unknown price stays unknown', () {
      const free = BookableService(id: 's', name: 'Avaliação', category: 'X');
      expect(const BookingLine(service: free).price, isNull);
    });
  });

  group('BookingCatalog', () {
    test('the owner books everything and may choose "Sem preferência"', () {
      final catalog = catalogOf();
      expect(catalog.onlyOwnAgenda, isFalse);
      expect(catalog.canChooseNoPreference, isTrue);
      expect(catalog.bookableServices, hasLength(2));
      expect(catalog.staff.map((s) => s.id), [juliana.id, carla.id, bianca.id]);
      expect(catalog.serviceById('svc-coloracao'), coloracao);
      expect(catalog.serviceById('none'), isNull);
    });

    test('a professional books only the services she does', () {
      final catalog = catalogOf(
        role: MembershipRole.professional,
        own: juliana.id,
      );
      expect(catalog.onlyOwnAgenda, isTrue);
      expect(catalog.canChooseNoPreference, isFalse);
      expect(catalog.bookableServices, [manicure]);
    });

    test('active professionals only', () {
      expect(manicure.activeStaff, [juliana, carla]);
    });
  });

  test('FitInTime in the salon clock', () {
    const time = FitInTime(8, 5);
    expect(time.label, '08:05');
    expect(time.iso, '08:05:00');
    expect(time, const FitInTime(8, 5));
    expect(time.hashCode, const FitInTime(8, 5).hashCode);
  });

  test('a month without a day reads it as closed', () {
    const month = MonthAvailability(
      year: 2026,
      month: 12,
      days: {8: DayLevel.few},
    );
    expect(month.levelOf(8), DayLevel.few);
    expect(month.levelOf(9), DayLevel.closed);
  });

  test('outside the hours on a closed day', () {
    const asked = BookingNeedsConfirmation([
      OutsideHoursStaff(staffMemberId: 'a', name: 'Carla', closedDay: true),
    ]);
    expect(asked.closedDay, isTrue);
  });

  group('SubmitSalonBooking', () {
    late FakeSalonBookingRepository repository;
    setUp(() => repository = FakeSalonBookingRepository());

    final fitIn = BookingSubmission(
      establishmentId: 'e1',
      clientId: 'c1',
      lines: [BookingLine(service: manicure, staffMemberId: carla.id)],
      requestId: 'r1',
      fitIn: const FitInRequest(
        date: SalonDate(2026, 12, 5),
        time: FitInTime(8, 30),
      ),
      staffNote: 'janela',
    );

    test('sends as it is', () async {
      await SubmitSalonBooking(repository)(fitIn);
      expect(repository.submissions.single, same(fitIn));
    });

    test('confirms the same fit-in with the same request id', () async {
      await SubmitSalonBooking(repository).confirm(fitIn);
      final sent = repository.submissions.single;
      expect(sent.requestId, 'r1');
      expect(sent.fitIn!.confirmOutsideHours, isTrue);
      expect(sent.fitIn!.time, const FitInTime(8, 30));
      expect(sent.fitIn!.date, const SalonDate(2026, 12, 5));
      expect(sent.staffNote, 'janela');
      expect(sent.lines, fitIn.lines);
    });

    test('a free slot needs no confirmation', () async {
      final free = BookingSubmission(
        establishmentId: 'e1',
        clientId: 'c1',
        lines: fitIn.lines,
        requestId: 'r2',
        startsAt: DateTime.utc(2026, 12, 8, 13),
      );
      await SubmitSalonBooking(repository).confirm(free);
      expect(repository.submissions.single, same(free));
    });
  });
}
