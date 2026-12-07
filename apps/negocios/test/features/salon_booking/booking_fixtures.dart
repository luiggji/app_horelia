import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';

const juliana = BookableStaff(id: 'staff-juliana', name: 'Juliana');
const carla = BookableStaff(id: 'staff-carla', name: 'Carla');
const bianca = BookableStaff(id: 'staff-bianca', name: 'Bianca', active: false);

const Money _r85 = Money.fromCents(8500);

const manicure = BookableService(
  id: 'svc-manicure',
  name: 'Manicure em gel',
  category: 'Unhas',
  duration: Duration(minutes: 90),
  price: _r85,
  staff: [juliana, carla, bianca],
);

const coloracao = BookableService(
  id: 'svc-coloracao',
  name: 'Coloração',
  category: 'Cabelo',
  duration: Duration(hours: 2),
  price: Money.fromCents(18000),
  priceFrom: true,
  optionsTitle: 'Comprimento',
  variants: [
    BookableOption(
      id: 'var-curto',
      name: 'Curto',
      duration: Duration(hours: 2),
      price: Money.fromCents(18000),
    ),
    BookableOption(
      id: 'var-medio',
      name: 'Médio',
      duration: Duration(minutes: 150),
      price: Money.fromCents(22000),
    ),
  ],
  addons: [
    BookableOption(
      id: 'add-hidratacao',
      name: 'Hidratação',
      duration: Duration(minutes: 20),
      price: Money.fromCents(4000),
    ),
  ],
  staff: [carla],
);

BookingCatalog catalogOf({
  MembershipRole role = MembershipRole.owner,
  String? own,
  List<BookableService>? services,
}) => BookingCatalog(
  zone: EstablishmentTimeZone.saoPaulo,
  role: role,
  ownStaffMemberId: own,
  services: services ?? [manicure, coloracao],
);

/// A [SalonBookingRepository] that answers what the test sets and records
/// what it was asked.
class FakeSalonBookingRepository implements SalonBookingRepository {
  Result<BookingCatalog> catalogResult = Success(catalogOf());
  Result<MonthAvailability>? monthResult;
  Result<List<DateTime>> slotsResult = Success([
    DateTime.utc(2026, 12, 8, 13),
    DateTime.utc(2026, 12, 8, 17),
  ]);
  Result<List<DateTime>> nearestResult = Success([
    DateTime.utc(2026, 12, 8, 16),
  ]);
  final List<Result<BookingOutcome>> submitResults = [];
  final List<Result<BookingOutcome>> rescheduleResults = [];
  final List<RescheduleSubmission> reschedules = [];
  final List<List<RescheduleMove>> movesAsked = [];

  final List<String> calls = [];
  final List<BookingSubmission> submissions = [];

  @override
  Future<Result<BookingCatalog>> catalog(String establishmentId) async {
    calls.add('catalog');
    return catalogResult;
  }

  @override
  Future<Result<MonthAvailability>> month(
    String establishmentId,
    List<BookingLine> lines, {
    required int year,
    required int month,
  }) async {
    calls.add('month:$year-$month');
    return monthResult ??
        Success(
          MonthAvailability(
            year: year,
            month: month,
            days: const {8: DayLevel.available, 9: DayLevel.few},
          ),
        );
  }

  @override
  Future<Result<List<DateTime>>> slots(
    String establishmentId,
    List<BookingLine> lines,
    SalonDate date,
  ) async {
    calls.add('slots:$date');
    return slotsResult;
  }

  @override
  Future<Result<List<DateTime>>> nearest(
    String establishmentId,
    List<BookingLine> lines,
    DateTime around,
  ) async {
    calls.add('nearest');
    return nearestResult;
  }

  @override
  Future<Result<BookingOutcome>> submit(BookingSubmission submission) async {
    calls.add('submit');
    submissions.add(submission);
    return submitResults.isEmpty
        ? const Failure(UnexpectedFailure())
        : submitResults.removeAt(0);
  }

  @override
  Future<Result<MonthAvailability>> rescheduleMonth(
    String appointmentId,
    List<RescheduleMove> moves, {
    required int year,
    required int month,
  }) async {
    calls.add('rescheduleMonth:$year-$month');
    movesAsked.add(moves);
    return monthResult ??
        Success(
          MonthAvailability(
            year: year,
            month: month,
            days: const {8: DayLevel.available},
          ),
        );
  }

  @override
  Future<Result<List<DateTime>>> rescheduleSlots(
    String appointmentId,
    List<RescheduleMove> moves,
    SalonDate date,
  ) async {
    calls.add('rescheduleSlots:$date');
    movesAsked.add(moves);
    return slotsResult;
  }

  @override
  Future<Result<BookingOutcome>> reschedule(
    RescheduleSubmission submission,
  ) async {
    calls.add('reschedule');
    reschedules.add(submission);
    return rescheduleResults.isEmpty
        ? const Failure(UnexpectedFailure())
        : rescheduleResults.removeAt(0);
  }
}
