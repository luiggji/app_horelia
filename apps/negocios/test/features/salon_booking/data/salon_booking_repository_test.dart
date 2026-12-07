import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/data/mappers/salon_booking_mapper.dart';
import 'package:horelia_negocios/features/salon_booking/data/repositories/supabase_salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/request_ids.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/salon_booking_service.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../helpers/rpc_fixture.dart';
import '../booking_fixtures.dart';

class _Services extends Mock implements SalonServicesRepository;

class _Establishments extends Mock implements EstablishmentsRepository;

Object? _answer(String name) {
  final json = rpcFixture(name);
  if (name.contains('.refusal.')) {
    final map = JsonReader.map(json);
    final detail = map['detail'];
    throw PostgrestException(
      message: map['message']! as String,
      code: map['code'] as String?,
      details: detail == null ? null : jsonEncode(detail),
    );
  }
  return json;
}

class _Service implements SalonBookingService {
  String fixture = 'get_availability_month';
  final List<Map<String, Object?>> calls = [];

  Future<Object?> _call(Map<String, Object?> call) async {
    calls.add(call);
    return _answer(fixture);
  }

  @override
  Future<Object?> getAvailabilityMonth({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required int year,
    required int month,
  }) => _call({'fn': 'month', 'lines': lines, 'year': year, 'month': month});

  @override
  Future<Object?> getAvailableSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required String date,
  }) => _call({'fn': 'slots', 'date': date});

  @override
  Future<Object?> getNearestSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime around,
  }) => _call({'fn': 'nearest', 'around': around});

  @override
  Future<Object?> bookAppointmentByEstablishment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required DateTime startsAt,
    required String requestId,
    String? staffNote,
  }) => _call({
    'fn': 'book',
    'starts': startsAt,
    'request': requestId,
    'note': staffNote,
  });

  @override
  Future<Object?> fitInAppointment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required String localDate,
    required String localTime,
    required bool confirmOutsideHours,
    required String requestId,
    String? staffNote,
  }) => _call({
    'fn': 'fit_in',
    'date': localDate,
    'time': localTime,
    'confirm': confirmOutsideHours,
    'request': requestId,
  });

  @override
  Future<Object?> getSalonRescheduleMonth({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required int year,
    required int month,
  }) => _call({'fn': 'rescheduleMonth', 'moves': moves, 'year': year});

  @override
  Future<Object?> getSalonRescheduleSlots({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required String date,
  }) => _call({'fn': 'rescheduleSlots', 'moves': moves, 'date': date});

  @override
  Future<Object?> rescheduleAppointmentByEstablishment({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    DateTime? startsAt,
    String? localDate,
    String? localTime,
    bool confirmOutsideHours = false,
  }) => _call({
    'fn': 'reschedule',
    'moves': moves,
    'starts': startsAt,
    'date': localDate,
    'time': localTime,
    'confirm': confirmOutsideHours,
  });
}

T _value<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late _Service service;
  late _Services services;
  late _Establishments establishments;
  late SupabaseSalonBookingRepository repository;

  final lines = [
    BookingLine(
      service: coloracao,
      variantId: 'var-medio',
      addonIds: const {'add-hidratacao'},
      staffMemberId: carla.id,
    ),
    const BookingLine(service: manicure),
  ];

  setUp(() {
    service = _Service();
    services = _Services();
    establishments = _Establishments();
    repository = SupabaseSalonBookingRepository(
      service: service,
      services: services,
      establishments: establishments,
    );
  });

  test('the lines as spec 005 takes them', () {
    expect(SalonBookingMapper.lines(lines), [
      {
        'service_id': 'svc-coloracao',
        'variant_id': 'var-medio',
        'addon_ids': ['add-hidratacao'],
        'staff_member_id': carla.id,
      },
      {
        'service_id': 'svc-manicure',
        'variant_id': null,
        'addon_ids': <String>[],
        'staff_member_id': null,
      },
    ]);
  });

  group('catalog', () {
    const salon = MyEstablishment(
      id: 'e1',
      name: 'Studio',
      status: EstablishmentStatus.approved,
      role: MembershipRole.professional,
      staffMemberId: 'staff-carla',
    );

    test('only the services on the air, with her role', () async {
      when(establishments.list).thenAnswer(
        (_) async => const Success(MyEstablishments(establishments: [salon])),
      );
      when(() => services.load('e1')).thenAnswer(
        (_) async => Success(
          SalonServices(
            zone: EstablishmentTimeZone.saoPaulo,
            categories: const [
              ServiceCategory(
                niche: Niche(id: 'n', name: 'Unhas'),
                services: [
                  SalonService(
                    id: 's1',
                    name: 'Manicure',
                    nicheId: 'n',
                    duration: Duration(minutes: 45),
                    price: Money.fromCents(4500),
                    priceMode: PriceMode.from,
                    staff: [
                      ServiceStaff(id: 'staff-carla', displayName: 'Carla'),
                    ],
                    variants: [
                      ServiceItem(id: 'v1', name: 'Curta'),
                      ServiceItem(name: 'sem id'),
                    ],
                    addons: [ServiceItem(id: 'a1', name: 'Francesinha')],
                  ),
                  SalonService(
                    id: 's2',
                    name: 'Pausado',
                    nicheId: 'n',
                    status: ServiceStatus.paused,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
      final catalog = _value(await repository.catalog('e1'));
      expect(catalog.role, MembershipRole.professional);
      expect(catalog.ownStaffMemberId, 'staff-carla');
      final only = catalog.services.single;
      expect(only.name, 'Manicure');
      expect(only.category, 'Unhas');
      expect(only.priceFrom, isTrue);
      expect(only.variants.single.id, 'v1');
      expect(only.addons.single.name, 'Francesinha');
      expect(only.staff.single.name, 'Carla');
    });

    test('a salon not hers is not found', () async {
      when(establishments.list)
          .thenAnswer((_) async => const Success(MyEstablishments()));
      expect(
        await repository.catalog('e1'),
        const Failure<BookingCatalog>(NotFoundFailure()),
      );
    });

    test('the failures of each read come through', () async {
      when(establishments.list)
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect(
        await repository.catalog('e1'),
        const Failure<BookingCatalog>(NetworkFailure()),
      );
      when(establishments.list).thenAnswer(
        (_) async => const Success(MyEstablishments(establishments: [salon])),
      );
      when(() => services.load('e1'))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      expect(await repository.catalog('e1'), isA<Failure<BookingCatalog>>());
    });
  });

  test('the month of the sample answer', () async {
    final month = _value(
      await repository.month('e1', lines, year: 2026, month: 12),
    );
    expect(month.levelOf(1), DayLevel.full);
    expect(month.levelOf(2), DayLevel.available);
    expect(month.levelOf(6), DayLevel.closed);
    expect(month.hasNext, isTrue);
    expect(month.hasPrevious, isFalse);
    expect(service.calls.single['year'], 2026);
  });

  test('a month reads only its own days and its levels', () {
    final month = SalonBookingMapper.month(
      {
        'days': [
          {'date': '2026-11-30', 'level': 'available'},
          {'date': '2026-12-03', 'level': 'few'},
          {'date': 'bad'},
        ],
      },
      year: 2026,
      month: 12,
    );
    expect(month.days, {3: DayLevel.few});
  });

  test('the slots and the nearest, in order', () async {
    service.fixture = 'get_available_slots';
    final slots = _value(
      await repository.slots('e1', lines, const SalonDate(2026, 12, 8)),
    );
    expect(slots.first, DateTime.utc(2026, 12, 8, 12));
    expect(slots, hasLength(14));
    expect(service.calls.single['date'], '2026-12-08');
    service.fixture = 'get_nearest_slots';
    final nearest = _value(
      await repository.nearest('e1', lines, DateTime.utc(2026, 12, 7, 15)),
    );
    expect(nearest, hasLength(3));
  });

  group('submit', () {
    BookingSubmission free({String? note}) => BookingSubmission(
      establishmentId: 'e1',
      clientId: 'c1',
      lines: lines,
      requestId: 'r1',
      startsAt: DateTime.utc(2026, 12, 8, 13),
      staffNote: note,
    );

    final fitIn = BookingSubmission(
      establishmentId: 'e1',
      clientId: 'c1',
      lines: lines,
      requestId: 'r2',
      fitIn: const FitInRequest(
        date: SalonDate(2026, 12, 5),
        time: FitInTime(8, 30),
      ),
    );

    test('booked: the detail of the appointment', () async {
      service.fixture = 'book_appointment_by_establishment';
      final outcome = _value(await repository.submit(free(note: '  ')));
      expect(
        (outcome as BookingDone).appointment.source,
        BookingSource.establishment,
      );
      expect(service.calls.single['note'], isNull);
      expect(service.calls.single['request'], 'r1');
    });

    test('a fit-in sends the day and the time of the salon', () async {
      service.fixture = 'fit_in_appointment';
      final outcome = _value(await repository.submit(fitIn));
      expect(outcome, isA<BookingDone>());
      expect(service.calls.single['date'], '2026-12-05');
      expect(service.calls.single['time'], '08:30:00');
      expect(service.calls.single['confirm'], isFalse);
    });

    test('outside the hours asks for the confirmation', () async {
      service.fixture = 'fit_in_appointment.refusal.outside_hours';
      final outcome = _value(await repository.submit(fitIn));
      final staff = (outcome as BookingNeedsConfirmation).staff.single;
      expect(staff.name, 'Carla');
      expect(staff.closedDay, isFalse);
    });

    test('what is in the way, of another salon without a name', () async {
      service.fixture = 'fit_in_appointment.refusal.agenda_conflict';
      final outcome = _value(await repository.submit(fitIn));
      final items = (outcome as BookingConflict).items;
      expect(items.first.clientName, 'Lívia Santos');
      expect(items.last.clientName, isNull);
    });

    test('her other appointment keeps its start in the failure', () async {
      service.fixture = 'fit_in_appointment.refusal.client_overlap';
      final failure =
          (await repository.submit(fitIn) as Failure).failure
              as ConflictFailure;
      final detail = JsonReader.map(
        JsonReader.map(
          rpcFixture('fit_in_appointment.refusal.client_overlap'),
        )['detail'],
      );
      expect(failure.code, ConflictCodes.clientOverlap);
      expect(
        failure.detail,
        DateTime.parse(detail['starts_at']! as String).toIso8601String(),
      );
    });

    for (final code in ['start_in_past', 'invalid_local_time']) {
      test('$code is a refusal with its code', () async {
        service.fixture = 'fit_in_appointment.refusal.$code';
        final failure =
            (await repository.submit(fitIn) as Failure).failure
                as ConflictFailure;
        expect(failure.code, code);
      });
    }

    test('an answer without the appointment is unexpected', () async {
      service.fixture = 'erase_salon_client';
      expect(
        await repository.submit(free()),
        const Failure<BookingOutcome>(UnexpectedFailure()),
      );
    });
  });

  group('reschedule', () {
    const moves = [RescheduleMove(itemId: 'i1', staffMemberId: 'staff-carla')];

    test('the month and the slots with the moves', () async {
      service.fixture = 'get_salon_reschedule_month';
      final month = _value(
        await repository.rescheduleMonth('a1', moves, year: 2026, month: 12),
      );
      final days = JsonReader.list(
        JsonReader.map(rpcFixture('get_salon_reschedule_month'))['days'],
      ).map(JsonReader.map);
      expect(days, isNotEmpty);
      for (final day in days) {
        final date = SalonDate.tryParse(day['date']! as String)!;
        expect(month.levelOf(date.day), switch (day['level']) {
          'available' => DayLevel.available,
          'few' => DayLevel.few,
          'full' => DayLevel.full,
          _ => DayLevel.closed,
        }, reason: '${day['date']}');
      }
      expect(service.calls.last['moves'], [
        {'item_id': 'i1', 'staff_member_id': 'staff-carla'},
      ]);
      service.fixture = 'get_salon_reschedule_slots';
      final slots = _value(
        await repository.rescheduleSlots(
          'a1',
          moves,
          const SalonDate(2026, 12, 7),
        ),
      );
      expect(
        slots,
        hasLength(
          JsonReader.list(
            JsonReader.map(rpcFixture('get_salon_reschedule_slots'))['slots'],
          ).length,
        ),
      );
      expect(service.calls.last['date'], '2026-12-07');
    });

    test('a free slot, then a fit-in', () async {
      service.fixture = 'reschedule_appointment_by_establishment';
      final outcome = _value(
        await repository.reschedule(
          RescheduleSubmission(
            appointmentId: 'a1',
            moves: moves,
            startsAt: DateTime.utc(2026, 12, 9, 17),
          ),
        ),
      );
      expect(outcome, isA<BookingDone>());
      expect(service.calls.last['starts'], DateTime.utc(2026, 12, 9, 17));
      await repository.reschedule(
        const RescheduleSubmission(
          appointmentId: 'a1',
          moves: moves,
          fitIn: FitInRequest(
            date: SalonDate(2026, 12, 9),
            time: FitInTime(7, 30),
            confirmOutsideHours: true,
          ),
        ),
      );
      expect(service.calls.last['date'], '2026-12-09');
      expect(service.calls.last['time'], '07:30:00');
      expect(service.calls.last['confirm'], isTrue);
    });

    test('already cancelled keeps the situation', () async {
      service.fixture = [
        'reschedule_appointment_by_establishment',
        'refusal',
        'invalid_appointment_status',
      ].join('.');
      final failure =
          (await repository.reschedule(
                RescheduleSubmission(
                  appointmentId: 'a1',
                  moves: moves,
                  startsAt: DateTime.utc(2026, 12, 9, 17),
                ),
              ) as Failure).failure
              as ConflictFailure;
      expect(failure.code, ConflictCodes.invalidAppointmentStatus);
      expect(
        failure.detail,
        JsonReader.map(
          rpcFixture(
            'reschedule_appointment_by_establishment.refusal.'
            'invalid_appointment_status',
          ),
        )['detail'],
      );
    });
  });

  test('the request ids are UUIDs of version 4, never the same', () {
    final id = randomRequestId();
    expect(
      RegExp(
        '^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-'
        r'[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
      ).hasMatch(id),
      isTrue,
    );
    expect(randomRequestId(), isNot(id));
  });
}
