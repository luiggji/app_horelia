import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/home/data/repositories/demo_home_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../../helpers/flow_e_fixtures.dart';

T _value<T>(Result<T> result) => (result as Success<T>).value;

AppFailure _failure<T>(Result<T> result) => (result as Failure<T>).failure;

const _invalidStatus = ConflictFailure(
  code: AppointmentConflicts.invalidStatus,
);

void main() {
  late DemoController demo;
  late DemoAppointmentsRepository repository;

  setUp(() {
    demo = DemoController(latency: Duration.zero, clock: wednesday)
      ..session.value = DemoSession.signedIn;
    repository = DemoAppointmentsRepository(demo);
  });

  tearDown(() async {
    await repository.dispose();
    demo.dispose();
  });

  group('lists', () {
    test('what is to come is in order, with the waitlist', () async {
      final upcoming = _value(await repository.upcoming());

      expect(
        [for (final appointment in upcoming.appointments) appointment.id],
        [
          DemoAppointments.nextId,
          DemoAppointments.blowDryId,
          DemoAppointments.browsId,
        ],
      );
      expect(upcoming.waitlist.single.id, DemoAppointments.waitlistId);
      expect(upcoming.waitlist.single.day, november(14));
      // Only the brows at Ateliê Íris were booked by the salon (spec 008).
      expect(
        [
          for (final appointment in upcoming.appointments)
            if (appointment.bookedByEstablishment) appointment.id,
        ],
        [DemoAppointments.browsId],
      );
    });

    test(
      'the dates are the ones of the V2 screens, relative to today',
      () async {
        final blowDry = _value(
          await repository.get(DemoAppointments.blowDryId),
        );

        expect(blowDry.start, november(13, 15));
        expect(blowDry.end, november(13, 17));
        expect(blowDry.services.last.start, november(13, 15, 45));
        expect(blowDry.total, const Money.fromReais(145));
        expect(blowDry.freeCancelUntil, november(12, 15));
        expect(blowDry.asksAttendance, isTrue);
        expect(blowDry.isWithinNotice(wednesday.nowUtc()), isTrue);
      },
    );

    test('what is over is the latest first', () async {
      final past = _value(await repository.past());

      expect(
        [for (final appointment in past) appointment.id],
        [
          DemoAppointments.pastDaliaBlowDryId,
          DemoAppointments.pastManicureId,
          DemoAppointments.pastLashesId,
          DemoAppointments.pastStraighteningId,
          DemoAppointments.pastBrowsId,
          DemoAppointments.pastCleansingId,
        ],
      );
      expect(past[0].canReview, isTrue);
      expect(past[0].start, november(10, 16));
      expect(past[1].canReview, isTrue);
      expect(
        past[2].start,
        ZonedDateTime.local(DemoPlaces.timeZone, 2026, 10, 24, 14),
      );
      expect(past[3].rating, 5);
      expect(past[5].status, AppointmentStatus.cancelledByClient);
    });

    test('the next one is the one Início shows', () async {
      final home = _value(await DemoHomeRepository(demo).getHome());
      final next = _value(await repository.upcoming()).appointments.first;

      expect(next.id, home.nextAppointment!.id);
      expect(next.start, home.nextAppointment!.start);
      expect(next.serviceNames, [home.nextAppointment!.serviceName]);
      // Within a day: the notice to cancel is over.
      expect(next.isWithinNotice(wednesday.nowUtc()), isFalse);
    });

    test('an appointment never falls on a Sunday, when places close', () async {
      // Friday: two days ahead is a Sunday.
      final onFriday = DemoController(
        latency: Duration.zero,
        clock: FixedClock(DateTime.utc(2026, 11, 13, 13)),
      )..session.value = DemoSession.signedIn;
      addTearDown(onFriday.dispose);
      final other = DemoAppointmentsRepository(onFriday);
      addTearDown(other.dispose);

      final blowDry = _value(await other.get(DemoAppointments.blowDryId));

      expect(blowDry.start, november(16, 15));
    });

    test('the empty scenario brings nothing', () async {
      demo.scenario.value = DemoScenario.empty;

      expect(_value(await repository.upcoming()).isEmpty, isTrue);
      expect(_value(await repository.past()), isEmpty);
    });

    test('a guest has no appointments', () async {
      demo.session.value = DemoSession.guest;

      expect(
        _failure(await repository.upcoming()),
        const UnauthenticatedFailure(),
      );
      expect(_failure(await repository.past()), const UnauthenticatedFailure());
      expect(
        _failure(await repository.get(DemoAppointments.blowDryId)),
        const UnauthenticatedFailure(),
      );
    });

    test('fails as the scenario says', () async {
      demo.scenario.value = DemoScenario.offline;
      expect(_failure(await repository.upcoming()), const NetworkFailure());

      demo.scenario.value = DemoScenario.error;
      expect(_failure(await repository.past()), const ServerFailure());
    });

    test('an appointment that is not hers is not found', () async {
      expect(_failure(await repository.get('nope')), const NotFoundFailure());
    });
  });

  group('confirming her presence', () {
    test('changes a confirmed appointment and tells the screens', () async {
      final changes = <void>[];
      final listening = repository.watchChanges().listen(changes.add);
      addTearDown(listening.cancel);

      final confirmed = _value(
        await repository.confirmAttendance(DemoAppointments.blowDryId),
      );
      await Future<void>.delayed(Duration.zero);

      expect(confirmed.status, AppointmentStatus.attendanceConfirmed);
      expect(confirmed.asksAttendance, isFalse);
      expect(changes, hasLength(1));
      expect(
        _value(await repository.get(DemoAppointments.blowDryId)).status,
        AppointmentStatus.attendanceConfirmed,
      );
    });

    test('twice is the same as once', () async {
      await repository.confirmAttendance(DemoAppointments.blowDryId);

      final again = await repository.confirmAttendance(
        DemoAppointments.blowDryId,
      );

      expect(_value(again).status, AppointmentStatus.attendanceConfirmed);
    });

    test('is refused once cancelled and after the visit', () async {
      expect(
        _failure(
          await repository.confirmAttendance(DemoAppointments.pastCleansingId),
        ),
        _invalidStatus,
      );
      expect(
        _failure(
          await repository.confirmAttendance(DemoAppointments.pastManicureId),
        ),
        _invalidStatus,
      );
    });
  });

  group('cancelling', () {
    test('within the notice moves it to the past ones', () async {
      final cancelled = _value(
        await repository.cancel(
          DemoAppointments.blowDryId,
          reason: CancelReason.unforeseen,
        ),
      );

      expect(cancelled.status, AppointmentStatus.cancelledByClient);
      final upcoming = _value(await repository.upcoming());
      expect(
        upcoming.appointments.map((appointment) => appointment.id),
        isNot(contains(DemoAppointments.blowDryId)),
      );
      expect(
        _value(await repository.past()).first.id,
        DemoAppointments.blowDryId,
      );
    });

    test('after the notice asks her to accept it first', () async {
      final refused = await repository.cancel(DemoAppointments.nextId);

      expect(
        _failure(refused),
        const ConflictFailure(code: AppointmentConflicts.cancelNoticePassed),
      );
      expect(
        _value(await repository.get(DemoAppointments.nextId)).isUpcoming,
        isTrue,
      );

      final accepted = await repository.cancel(
        DemoAppointments.nextId,
        acceptLate: true,
      );

      expect(_value(accepted).status, AppointmentStatus.cancelledByClient);
    });

    test('is refused for what is already over', () async {
      expect(
        _failure(await repository.cancel(DemoAppointments.pastManicureId)),
        _invalidStatus,
      );
    });
  });

  group('rescheduling', () {
    test('the calendar is the one of the place, from today', () async {
      final month = _value(
        await repository.rescheduleDays(
          DemoAppointments.blowDryId,
          year: 2026,
          month: 11,
        ),
      );

      expect(month.today, november(11));
      expect(month.hasPrevious, isFalse);
      expect(month.hasNext, isTrue);
      expect(month.levelOf(november(10)), AvailabilityLevel.closed);
      expect(month.levelOf(november(11)), AvailabilityLevel.few);
      expect(month.levelOf(november(14)), AvailabilityLevel.full);
      expect(month.levelOf(november(15)), AvailabilityLevel.closed);
      expect(month.levelOf(november(16)), AvailabilityLevel.available);
    });

    test('the free times of a day leave out a full day', () async {
      final monday = _value(
        await repository.rescheduleSlots(
          DemoAppointments.blowDryId,
          november(16),
        ),
      );
      final saturday = _value(
        await repository.rescheduleSlots(
          DemoAppointments.blowDryId,
          november(14),
        ),
      );

      expect(monday, hasLength(6));
      expect(monday.first, november(16, 9));
      expect(saturday, isEmpty);
    });

    test(
      'moves every service, the deadline and asks her again later',
      () async {
        await repository.confirmAttendance(DemoAppointments.blowDryId);

        final moved = _value(
          await repository.reschedule(
            DemoAppointments.blowDryId,
            november(16, 10, 30),
          ),
        );

        expect(moved.start, november(16, 10, 30));
        expect(moved.end, november(16, 12, 30));
        expect(moved.services.first.start, november(16, 10, 30));
        expect(moved.services.last.start, november(16, 11, 15));
        expect(moved.freeCancelUntil, november(15, 10, 30));
        expect(moved.status, AppointmentStatus.confirmed);
        expect(moved.asksAttendance, isFalse);
        expect(moved.total, const Money.fromReais(145));
      },
    );

    test('offers what the agenda of her professionals leaves, and frees '
        'the old time once moved', () async {
      Future<List<ZonedDateTime>> manicureOn(ZonedDateTime day) async {
        final slots = await repository.rescheduleSlots(
          DemoAppointments.nextId,
          day,
        );
        return _value<List<ZonedDateTime>>(slots);
      }

      // Bianca does the manicure of the blow-dry on Friday, 15:45 to 17:00.
      expect(await manicureOn(november(13)), [
        november(13, 9),
        november(13, 10, 30),
        november(13, 11),
        november(13, 14),
      ]);
      expect(
        _failure(
          await repository.reschedule(
            DemoAppointments.nextId,
            november(13, 16, 30),
          ),
        ),
        const ConflictFailure(code: ConflictCodes.slotUnavailable),
      );

      await repository.reschedule(
        DemoAppointments.blowDryId,
        november(16, 10, 30),
      );

      expect(await manicureOn(november(13)), hasLength(6));
      expect(await manicureOn(november(16)), [
        november(16, 9),
        november(16, 14),
        november(16, 15, 30),
        november(16, 16, 30),
      ]);

      await repository.cancel(DemoAppointments.blowDryId);
      expect(await manicureOn(november(16)), hasLength(6));
    });

    test('is refused for a time that is not free', () async {
      final taken = await repository.reschedule(
        DemoAppointments.blowDryId,
        november(16, 12),
      );
      final full = await repository.reschedule(
        DemoAppointments.blowDryId,
        november(14, 9),
      );

      const unavailable = ConflictFailure(code: ConflictCodes.slotUnavailable);
      expect(_failure(taken), unavailable);
      expect(_failure(full), unavailable);
    });

    test('loses the time to someone else in that scenario', () async {
      demo.scenario.value = DemoScenario.slotUnavailable;

      final result = await repository.reschedule(
        DemoAppointments.blowDryId,
        november(16, 9),
      );

      expect(
        _failure(result),
        const ConflictFailure(code: ConflictCodes.slotUnavailable),
      );
    });

    test('is only for what is still to come', () async {
      expect(
        _failure(
          await repository.rescheduleDays(
            DemoAppointments.pastManicureId,
            year: 2026,
            month: 11,
          ),
        ),
        _invalidStatus,
      );
      expect(
        _failure(
          await repository.reschedule(
            DemoAppointments.pastManicureId,
            november(16, 9),
          ),
        ),
        _invalidStatus,
      );
    });
  });

  group('rescheduling after the notice', () {
    const used = ConflictFailure(code: AppointmentConflicts.lateRescheduleUsed);

    test('within the notice is free and keeps the late one', () async {
      final moved = _value(
        await repository.reschedule(
          DemoAppointments.blowDryId,
          november(16, 10, 30),
        ),
      );
      final again = _value(
        await repository.reschedule(
          DemoAppointments.blowDryId,
          november(17, 9),
        ),
      );

      expect(moved.lateRescheduleAvailable, isTrue);
      expect(again.lateRescheduleAvailable, isTrue);
      expect(again.canReschedule(wednesday.nowUtc()), isTrue);
    });

    test('happens once; inside the notice again, only cancelling is '
        'left', () async {
      // The manicure is today at 16:00: the 24 hours are over.
      final before = _value(await repository.get(DemoAppointments.nextId));
      expect(before.isWithinNotice(wednesday.nowUtc()), isFalse);
      expect(before.canReschedule(wednesday.nowUtc()), isTrue);

      // Tomorrow at 9:00 is also within 24 hours.
      final moved = _value(
        await repository.reschedule(DemoAppointments.nextId, november(12, 9)),
      );

      expect(moved.start, november(12, 9));
      expect(moved.lateRescheduleAvailable, isFalse);
      expect(moved.canReschedule(wednesday.nowUtc()), isFalse);
      expect(
        _failure(
          await repository.reschedule(
            DemoAppointments.nextId,
            november(12, 10, 30),
          ),
        ),
        used,
      );
      expect(
        _failure(
          await repository.rescheduleDays(
            DemoAppointments.nextId,
            year: 2026,
            month: 11,
          ),
        ),
        used,
      );
      expect(
        _failure(
          await repository.rescheduleSlots(
            DemoAppointments.nextId,
            november(12),
          ),
        ),
        used,
      );
      final cancelled = _value(
        await repository.cancel(DemoAppointments.nextId, acceptLate: true),
      );
      expect(cancelled.status, AppointmentStatus.cancelledByClient);
    });

    test('moved far away, it is free again until the new notice is '
        'over', () async {
      final moved = _value(
        await repository.reschedule(DemoAppointments.nextId, november(16, 9)),
      );

      expect(moved.lateRescheduleAvailable, isFalse);
      expect(moved.canReschedule(wednesday.nowUtc()), isTrue);
      // On Sunday at 10:00 the 24 hours before Monday 9:00 are over.
      expect(moved.canReschedule(november(15, 10).utc), isFalse);
      expect(
        _value(
          await repository.reschedule(DemoAppointments.nextId, november(17, 9)),
        ).start,
        november(17, 9),
      );
    });

    test('a time someone took first does not use it up', () async {
      demo.scenario.value = DemoScenario.slotUnavailable;
      await repository.reschedule(DemoAppointments.nextId, november(12, 9));
      demo.scenario.value = DemoScenario.normal;

      final after = _value(await repository.get(DemoAppointments.nextId));
      expect(after.lateRescheduleAvailable, isTrue);
      expect(after.start, november(11, 16));
    });
  });

  group('reviews (spec 007)', () {
    test('the rated visits come with their review', () async {
      final lashes = _value(
        await repository.get(DemoAppointments.pastLashesId),
      );
      expect(lashes.review!.status, MyReviewStatus.published);
      expect(lashes.review!.rating, 5);
      expect(lashes.canReview, isFalse);
      expect(lashes.reviewDeadline, isNotNull);
    });

    test('a review kept or deleted shows on the visit', () async {
      final changes = <void>[];
      final subscription = repository.watchChanges().listen(changes.add);
      final summary = MyReviewSummary(
        id: 'r1',
        status: MyReviewStatus.published,
        rating: 4,
        publishedAt: november(11, 10),
      );
      repository.applyReview(DemoAppointments.pastManicureId, review: summary);
      var manicure = _value(
        await repository.get(DemoAppointments.pastManicureId),
      );
      expect(manicure.rating, 4);
      expect(manicure.review, summary);
      expect(manicure.canReview, isFalse);

      repository.applyReview(DemoAppointments.pastManicureId, review: null);
      manicure = _value(await repository.get(DemoAppointments.pastManicureId));
      expect(manicure.rating, isNull);
      expect(manicure.canReview, isTrue);
      await pumpEventQueue();
      expect(changes, hasLength(2));
      await subscription.cancel();
    });

    test('a review off the profile shows no rating', () async {
      repository.applyReview(
        DemoAppointments.pastManicureId,
        review: MyReviewSummary(
          id: 'r1',
          status: MyReviewStatus.takenDown,
          rating: 2,
          publishedAt: november(11, 10),
          takenDownReason: 'Dado pessoal no texto.',
        ),
      );
      final manicure = _value(
        await repository.get(DemoAppointments.pastManicureId),
      );
      expect(manicure.rating, isNull);
      expect(manicure.canReview, isFalse);
    });

    test('an unknown visit changes nothing', () {
      repository.applyReview('nope', review: null);
    });
  });

  test('changes the reminder of what is to come', () async {
    final changed = _value(
      await repository.setReminder(
        DemoAppointments.blowDryId,
        ReminderLead.hours2,
      ),
    );

    expect(changed.reminder, ReminderLead.hours2);
    expect(
      _failure(
        await repository.setReminder(
          DemoAppointments.pastManicureId,
          ReminderLead.hours2,
        ),
      ),
      _invalidStatus,
    );
  });

  test('leaves the waitlist, once', () async {
    final changes = <void>[];
    final listening = repository.watchChanges().listen(changes.add);
    addTearDown(listening.cancel);

    expect(
      (await repository.leaveWaitlist(DemoAppointments.waitlistId)).isSuccess,
      isTrue,
    );
    await Future<void>.delayed(Duration.zero);

    expect(_value(await repository.upcoming()).waitlist, isEmpty);
    expect(changes, hasLength(1));
    expect(
      _failure(await repository.leaveWaitlist(DemoAppointments.waitlistId)),
      const NotFoundFailure(),
    );
  });

  test('starts over with the demonstration', () async {
    await repository.cancel(DemoAppointments.blowDryId);

    demo
      ..reset()
      ..session.value = DemoSession.signedIn;

    expect(
      _value(await repository.get(DemoAppointments.blowDryId)).isUpcoming,
      isTrue,
    );
  });
}
