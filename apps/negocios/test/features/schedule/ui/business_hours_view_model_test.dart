import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_state.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/business_hours_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../schedule_fixtures.dart';

class _MockRepository extends Mock implements SalonScheduleRepository;

const _salon = 'e';

const _trimmed = [TrimmedSchedule(staffMemberId: 'ana', displayName: 'Ana')];

void main() {
  late _MockRepository repository;
  late RecordingAnalytics analytics;

  setUpAll(() {
    registerFallbackValue(WeekHours.closed);
    registerFallbackValue(const SalonDate(2026, 1, 1));
  });

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalytics();
    when(() => repository.load(_salon))
        .thenAnswer((_) async => Success(boardSchedule()));
  });

  BusinessHoursViewModel build() => BusinessHoursViewModel(
    repository,
    establishmentId: _salon,
    analytics: analytics,
  );

  Future<BusinessHoursViewModel> loaded() async {
    final viewModel = build();
    await viewModel.load();
    return viewModel;
  }

  HoursForm formOf(BusinessHoursViewModel viewModel) => viewModel.form!;

  group('loading', () {
    blocTest<BusinessHoursViewModel, BusinessHoursState>(
      'shows the week as saved, nothing to save',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const BusinessHoursState.loading(),
        isA<BusinessHoursEditing>()
            .having((s) => s.form.dirty, 'dirty', isFalse)
            .having((s) => s.form.canEdit, 'can edit', isTrue)
            .having((s) => s.form.draft.day(3).ranges.length, 'wednesday', 2),
      ],
    );

    blocTest<BusinessHoursViewModel, BusinessHoursState>(
      'without internet, says so; retry reads again',
      setUp: () =>
          when(() => repository.load(_salon))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.retry(),
      expect: () => [
        const BusinessHoursState.loading(),
        isA<BusinessHoursFailure>().having((s) => s.offline, 'offline', true),
      ],
    );

    test('an error is not offline', () async {
      when(() => repository.load(_salon))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      final viewModel = await loaded();
      expect((viewModel.state as BusinessHoursFailure).offline, isFalse);
      expect(viewModel.form, isNull);
      expect(viewModel.busy, isFalse);
      expect(viewModel.dirty, isFalse);
      expect(viewModel.prepareSave(), isNull);
      expect(await viewModel.commitHours(), isA<Failure<void>>());
      expect(await viewModel.removeClosure('c1'), isA<Failure<void>>());
    });
  });

  group('typing the week', () {
    test(
      'opens, changes, adds and removes ranges; discarding goes back',
      () async {
        final viewModel = await loaded();
        viewModel
          ..setOpen(7, open: true)
          ..setRange(7, 0, const RangeDraft(start: '10:00', end: '14:00'))
          ..addRange(7);
        expect(formOf(viewModel).draft.day(7).ranges.length, 2);
        expect(viewModel.dirty, isTrue);
        viewModel.removeRange(7, 1);
        expect(formOf(viewModel).draft.day(7).ranges.single.start, '10:00');
        viewModel.discard();
        expect(viewModel.dirty, isFalse);
      },
    );

    test('only the owner types (FR-005)', () async {
      when(() => repository.load(_salon))
          .thenAnswer((_) async => Success(boardSchedule(canEdit: false)));
      final viewModel = await loaded()
        ..setOpen(7, open: true);
      expect(viewModel.dirty, isFalse);
      expect(viewModel.prepareSave(), isNull);
    });

    test('a wrong range is pointed at and the rest stays typed; fixing it '
        'clears the warning', () async {
      final viewModel = await loaded()
        ..setRange(2, 0, const RangeDraft(start: '19:00', end: '09:00'))
        ..setRange(6, 0, const RangeDraft(start: '08:00', end: '14:00'));
      expect(viewModel.prepareSave(), isNull);
      final state = viewModel.state as BusinessHoursEditing;
      expect(state.issues, [
        (weekday: 2, index: 0, issue: RangeIssue.inverted),
      ]);
      expect(state.form.draft.day(6).ranges.single.end, '14:00');
      viewModel.setRange(2, 0, const RangeDraft(start: '09:00', end: '19:00'));
      expect((viewModel.state as BusinessHoursEditing).issues, isEmpty);
    });

    test('nothing changed: nothing to save', () async {
      final viewModel = await loaded();
      expect(viewModel.prepareSave(), isNull);
    });

    test('the change of the preview carries the week typed', () async {
      final viewModel = await loaded()
        ..setRange(6, 0, const RangeDraft(start: '08:00', end: '14:00'));
      final change = viewModel.prepareSave()!;
      expect(change.week, contains(hourRange(6, '08:00', '14:00')));
      expect(change.week.length, boardHours.ranges.length);
    });
  });

  group('saving the week (choice 3B)', () {
    test('saves with the trim, says who was cut and reads it again', () async {
      final saved = WeekHours([
        for (final r in boardHours.ranges)
          if (r.weekday == 6) hourRange(6, '08:00', '14:00') else r,
      ]);
      when(() => repository.saveBusinessHours(_salon, saved, trim: true))
          .thenAnswer((_) async => const Success(_trimmed));
      final viewModel = await loaded()
        ..setRange(6, 0, const RangeDraft(start: '08:00', end: '14:00'));
      when(() => repository.load(_salon)).thenAnswer(
        (_) async => Success(
          SalonSchedule(
            zone: EstablishmentTimeZone.saoPaulo,
            canEdit: true,
            businessHours: saved,
          ),
        ),
      );
      final states = <BusinessHoursState>[];
      final sub = viewModel.stream.listen(states.add);
      final result = await viewModel.commitHours();
      await sub.cancel();
      expect(result.isSuccess, isTrue);
      expect(states.first, isA<BusinessHoursSaving>());
      final last = viewModel.state as BusinessHoursEditing;
      expect(last.notice, HoursNotice.hoursSaved);
      expect(last.trimmed, _trimmed);
      expect(last.form.dirty, isFalse);
      expect(last.form.schedule.businessHours.closesAt(6), wall('14:00'));
      expect(analytics.described, [
        'schedule_hours_saved {trimmed: true, schedules: 1}',
      ]);
      viewModel.noticeShown();
      expect((viewModel.state as BusinessHoursEditing).notice, isNull);
      expect((viewModel.state as BusinessHoursEditing).trimmed, isEmpty);
    });

    test('a read failure after saving keeps the week typed as saved', () async {
      when(() => repository.saveBusinessHours(_salon, any(), trim: true))
          .thenAnswer((_) async => const Success([]));
      final viewModel = await loaded()
        ..setOpen(7, open: true);
      when(() => repository.load(_salon))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      await viewModel.commitHours();
      final state = viewModel.state as BusinessHoursEditing;
      expect(state.form.dirty, isFalse);
      expect(state.form.draft.day(7).open, isTrue);
      expect(analytics.described, [
        'schedule_hours_saved {trimmed: false, schedules: 0}',
      ]);
    });

    test('a refusal keeps everything typed; the sheet says why', () async {
      when(() => repository.saveBusinessHours(_salon, any(), trim: true))
          .thenAnswer(
            (_) async => const Failure(
              ConflictFailure(code: ConflictCodes.establishmentClosed),
            ),
          );
      final viewModel = await loaded()
        ..setOpen(7, open: true);
      final result = await viewModel.commitHours();
      expect(result.isFailure, isTrue);
      final state = viewModel.state as BusinessHoursEditing;
      expect(state.failure, isNull);
      expect(state.form.draft.day(7).open, isTrue);
      expect(analytics.events, isEmpty);
    });

    test('a second tap while saving does nothing (rule 13)', () async {
      final gate = Completer<Result<List<TrimmedSchedule>>>();
      when(() => repository.saveBusinessHours(_salon, any(), trim: true))
          .thenAnswer((_) => gate.future);
      final viewModel = await loaded()
        ..setOpen(7, open: true);
      final first = viewModel.commitHours();
      expect(viewModel.busy, isTrue);
      expect(await viewModel.commitHours(), isA<Failure<void>>());
      viewModel.setOpen(1, open: true);
      expect(viewModel.form!.draft.day(1).open, isFalse);
      gate.complete(const Success([]));
      await first;
      verify(() => repository.saveBusinessHours(_salon, any(), trim: true))
          .called(1);
    });
  });

  group('closures and holidays', () {
    test('a closure keeps the week typed and says it was added', () async {
      when(
        () => repository.addClosure(
          _salon,
          startsOn: const SalonDate(2027, 2, 16),
          endsOn: const SalonDate(2027, 2, 17),
          note: 'Carnaval',
        ),
      ).thenAnswer((_) async => const Success('c9'));
      final viewModel = await loaded()
        ..setOpen(7, open: true);
      final states = <BusinessHoursState>[];
      final sub = viewModel.stream.listen(states.add);
      final result = await viewModel.addClosure(
        startsOn: const SalonDate(2027, 2, 16),
        endsOn: const SalonDate(2027, 2, 17),
        note: 'Carnaval',
      );
      await sub.cancel();
      expect(result.isSuccess, isTrue);
      expect((states.first as BusinessHoursEditing).busy, isTrue);
      final last = viewModel.state as BusinessHoursEditing;
      expect(last.busy, isFalse);
      expect(last.notice, HoursNotice.closureAdded);
      expect(last.form.draft.day(7).open, isTrue);
    });

    test('a closure refused by a booked time: the sheet says it, the screen '
        'does not repeat it', () async {
      when(
        () => repository.addClosure(
          _salon,
          startsOn: any(named: 'startsOn'),
          endsOn: any(named: 'endsOn'),
        ),
      ).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: ConflictCodes.agendaConflict)),
      );
      final viewModel = await loaded();
      final result = await viewModel.addClosure(
        startsOn: const SalonDate(2026, 12, 5),
        endsOn: const SalonDate(2026, 12, 7),
      );
      expect(result.isFailure, isTrue);
      final state = viewModel.state as BusinessHoursEditing;
      expect(state.failure, isNull);
      expect(state.notice, isNull);
    });

    test('removing a closure that failed says so', () async {
      when(() => repository.removeClosure('c1'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      final viewModel = await loaded();
      await viewModel.removeClosure('c1');
      expect(
        (viewModel.state as BusinessHoursEditing).failure,
        isA<NetworkFailure>(),
      );
      viewModel.noticeShown();
      expect((viewModel.state as BusinessHoursEditing).failure, isNull);
      // Nothing to clear: the same state.
      final before = viewModel.state;
      viewModel.noticeShown();
      expect(viewModel.state, same(before));
    });

    test('removing, opening and closing a holiday', () async {
      when(() => repository.removeClosure('c1'))
          .thenAnswer((_) async => const Success(null));
      when(() => repository.setHolidayOpening(_salon, 'h1', opens: true))
          .thenAnswer((_) async => const Success(null));
      when(() => repository.setHolidayOpening(_salon, 'h2', opens: false))
          .thenAnswer((_) async => const Success(null));
      final viewModel = await loaded();
      await viewModel.removeClosure('c1');
      expect(
        (viewModel.state as BusinessHoursEditing).notice,
        HoursNotice.closureRemoved,
      );
      await viewModel.openHoliday('h1');
      expect(
        (viewModel.state as BusinessHoursEditing).notice,
        HoursNotice.holidayOpened,
      );
      await viewModel.closeHoliday('h2');
      expect(
        (viewModel.state as BusinessHoursEditing).notice,
        HoursNotice.holidayClosed,
      );
    });

    test('a read failure after the action keeps the salon on screen', () async {
      when(() => repository.removeClosure('c1'))
          .thenAnswer((_) async => const Success(null));
      final viewModel = await loaded();
      when(() => repository.load(_salon))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      await viewModel.removeClosure('c1');
      final state = viewModel.state as BusinessHoursEditing;
      expect(state.form.schedule.closures.single.id, 'c1');
      expect(state.notice, HoursNotice.closureRemoved);
    });

    test('one action at a time (rule 13)', () async {
      final gate = Completer<Result<void>>();
      when(() => repository.removeClosure('c1')).thenAnswer((_) => gate.future);
      final viewModel = await loaded();
      final first = viewModel.removeClosure('c1');
      expect(viewModel.busy, isTrue);
      expect(await viewModel.openHoliday('h1'), isA<Failure<void>>());
      gate.complete(const Success(null));
      await first;
      verifyNever(
        () => repository.setHolidayOpening(
          any(),
          any(),
          opens: any(named: 'opens'),
        ),
      );
    });
  });

  test('closing while waiting changes nothing after', () async {
    final gate = Completer<Result<SalonSchedule>>();
    when(() => repository.load(_salon)).thenAnswer((_) => gate.future);
    final viewModel = build();
    final loading = viewModel.load();
    await viewModel.close();
    gate.complete(Success(boardSchedule()));
    await loading;
    expect(viewModel.state, const BusinessHoursState.loading());
  });
}
