import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/time_off.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/schedule/domain/repositories/salon_schedule_repository.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_state.dart';
import 'package:horelia_negocios/features/schedule/ui/view_models/time_off_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../schedule_fixtures.dart';

class _MockRepository extends Mock implements SalonScheduleRepository;

const _salon = 'e';

final EstablishmentTimeZone _manaus = EstablishmentTimeZone.parse(
  'America/Manaus',
).valueOrNull!;

final List<TimeOff> _timeOff = [
  TimeOff(
    id: 'now',
    staffMemberId: 'ana',
    kind: TimeOffKind.vacation,
    startsAt: DateTime.utc(2026, 12, 1, 3),
    endsAt: DateTime.utc(2026, 12, 6, 3),
    allDay: true,
    reason: 'viagem',
    started: true,
  ),
  TimeOff(
    id: 'later',
    staffMemberId: 'ju',
    kind: TimeOffKind.dayOff,
    startsAt: DateTime.utc(2026, 12, 13, 3),
    endsAt: DateTime.utc(2026, 12, 14, 3),
    allDay: true,
  ),
];

const _vacation = TimeOffDraft(
  staffMemberId: 'ana',
  kind: TimeOffKind.vacation,
  startsOn: SalonDate(2027, 1, 6),
  endsOn: SalonDate(2027, 1, 15),
  reason: 'viagem',
);

void main() {
  late _MockRepository repository;
  late RecordingAnalytics analytics;

  setUpAll(
    () => registerFallbackValue(
      TimeOffRequest(
        staffMemberId: 'x',
        kind: TimeOffKind.block,
        startsAt: DateTime.utc(2026),
        endsAt: DateTime.utc(2026),
      ),
    ),
  );

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalytics();
    when(() => repository.load(_salon))
        .thenAnswer((_) async => Success(boardSchedule(timeOff: _timeOff)));
  });

  TimeOffViewModel build({String? staff}) => TimeOffViewModel(
    repository,
    establishmentId: _salon,
    initialStaff: staff,
    analytics: analytics,
  );

  Future<TimeOffViewModel> loaded({String? staff}) async {
    final viewModel = build(staff: staff);
    await viewModel.load();
    return viewModel;
  }

  TimeOffSuccess shown(TimeOffViewModel viewModel) =>
      viewModel.state as TimeOffSuccess;

  group('the list', () {
    blocTest<TimeOffViewModel, TimeOffState>(
      'under way first, then the ones ahead',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const TimeOffState.loading(),
        isA<TimeOffSuccess>()
            .having((s) => s.filter, 'filter', isNull)
            .having((s) => s.underWay.single.id, 'under way', 'now')
            .having((s) => s.ahead.single.id, 'ahead', 'later')
            .having((s) => s.manyStaff, 'many', isTrue),
      ],
    );

    blocTest<TimeOffViewModel, TimeOffState>(
      'without internet, says so',
      setUp: () =>
          when(() => repository.load(_salon))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.retry(),
      expect: () => [
        const TimeOffState.loading(),
        isA<TimeOffFailure>().having((s) => s.offline, 'offline', true),
      ],
    );

    test('the professional of the link filters, one of another salon does '
        'not', () async {
      expect(shown(await loaded(staff: 'ju')).filter, 'ju');
      expect(shown(await loaded(staff: 'other')).filter, isNull);
    });

    test('the filter shows one professional', () async {
      final viewModel = await loaded()
        ..setFilter('ju');
      expect(shown(viewModel).shown.single.id, 'later');
      viewModel.setFilter(null);
      expect(shown(viewModel).shown.length, 2);
    });

    test('nothing to do before the list is read', () async {
      when(() => repository.load(_salon))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      final viewModel = await loaded();
      expect((viewModel.state as TimeOffFailure).offline, isFalse);
      viewModel
        ..setFilter('ana')
        ..openForm()
        ..closeForm()
        ..selectStaff('ana')
        ..noticeShown();
      expect(viewModel.prepare(), isNull);
      expect(await viewModel.commit(), isA<Failure<void>>());
      await viewModel.cancel('now');
      expect(viewModel.busy, isFalse);
      expect(viewModel.dirty, isFalse);
      verifyNever(() => repository.cancelTimeOff(any()));
    });
  });

  group('"Lançar folga"', () {
    test('starts with the professional of the filter', () async {
      final viewModel = await loaded(staff: 'ana')
        ..openForm();
      expect(shown(viewModel).form?.draft.staffMemberId, 'ana');
      expect(viewModel.dirty, isFalse);
      viewModel.edit((d) => d.copyWith(kind: TimeOffKind.vacation));
      expect(viewModel.dirty, isTrue);
      viewModel.closeForm();
      expect(shown(viewModel).form, isNull);
    });

    test('a professional sees only herself, already chosen', () async {
      when(() => repository.load(_salon)).thenAnswer(
        (_) async => Success(
          SalonSchedule(
            zone: EstablishmentTimeZone.saoPaulo,
            businessHours: boardHours,
            canManageTimeOff: true,
            staff: [
              StaffSchedule(
                staffMemberId: 'bia',
                displayName: 'Bianca',
                week: boardHours,
              ),
            ],
          ),
        ),
      );
      final viewModel = await loaded()
        ..openForm();
      expect(shown(viewModel).form?.draft.staffMemberId, 'bia');
      expect(shown(viewModel).manyStaff, isFalse);
    });

    test('without can_manage_time_off it does not open (FR-008)', () async {
      when(() => repository.load(_salon)).thenAnswer(
        (_) async => Success(boardSchedule(canManageTimeOff: false)),
      );
      final viewModel = await loaded()
        ..openForm();
      expect(shown(viewModel).form, isNull);
    });

    test('another professional clears the days (rule 14)', () async {
      final viewModel = await loaded()
        ..openForm()
        ..selectStaff('ana')
        ..edit(
          (d) => d.copyWith(
            startsOn: const SalonDate(2027, 1, 6),
            endsOn: const SalonDate(2027, 1, 15),
          ),
        );
      expect(shown(viewModel).form?.draft.startsOn, isNotNull);
      viewModel.selectStaff('ju');
      final form = shown(viewModel).form!;
      expect(form.draft.startsOn, isNull);
      expect(form.draft.endsOn, isNull);
      // A professional no longer active is said at once (FR-021).
      expect(form.issues, {TimeOffIssue.staffInactive});
      viewModel.selectStaff('ana');
      expect(shown(viewModel).form!.issues, isEmpty);
    });

    test('what is missing is pointed at and follows the typing', () async {
      final viewModel = await loaded()
        ..openForm();
      expect(viewModel.prepare(), isNull);
      expect(shown(viewModel).form!.issues, {
        TimeOffIssue.staffMissing,
        TimeOffIssue.startMissing,
        TimeOffIssue.endMissing,
      });
      viewModel.edit((_) => _vacation);
      expect(shown(viewModel).form!.issues, isEmpty);
    });

    test('the preview asks the days in the salon zone, never the browser '
        '(R15)', () async {
      when(() => repository.load(_salon))
          .thenAnswer((_) async => Success(boardSchedule(zone: _manaus)));
      final viewModel = await loaded()
        ..openForm()
        ..edit((_) => _vacation);
      final change = viewModel.prepare()!;
      expect(change.staffMemberId, 'ana');
      expect(change.startsAt, DateTime.utc(2027, 1, 6, 4));
      expect(change.endsAt, DateTime.utc(2027, 1, 16, 4));
    });

    test('saved: the list is read again, the form closes', () async {
      when(() => repository.createTimeOff(any()))
          .thenAnswer((_) async => const Success('new'));
      final viewModel = await loaded()
        ..openForm()
        ..edit((_) => _vacation);
      final states = <TimeOffState>[];
      final sub = viewModel.stream.listen(states.add);
      final result = await viewModel.commit();
      await sub.cancel();
      expect(result.isSuccess, isTrue);
      expect((states.first as TimeOffSuccess).form?.saving, isTrue);
      final last = viewModel.state as TimeOffSuccess;
      expect(last.form, isNull);
      expect(last.notice, TimeOffNotice.saved);
      final request =
          verify(() => repository.createTimeOff(captureAny())).captured.single
              as TimeOffRequest;
      expect(request.startsAt, DateTime.utc(2027, 1, 6, 3));
      expect(request.reason, 'viagem');
      // No name, reason or date in the event (ADR-0023).
      expect(analytics.described, [
        'time_off_saved {kind: vacation, all_day: true}',
      ]);
      viewModel.noticeShown();
      expect(shown(viewModel).notice, isNull);
    });

    test('each kind is a fixed name in the event', () async {
      when(() => repository.createTimeOff(any()))
          .thenAnswer((_) async => const Success('new'));
      final viewModel = await loaded();
      for (final kind in [
        TimeOffKind.dayOff,
        TimeOffKind.block,
        TimeOffKind.other,
      ]) {
        viewModel
          ..openForm()
          ..edit((_) => _vacation.copyWith(kind: kind));
        await viewModel.commit();
      }
      expect(analytics.names.length, 3);
      expect(analytics.events.map((e) => e.$2!['kind']), [
        'day_off',
        'block',
        'other',
      ]);
    });

    test('a refusal keeps everything typed and points at its field', () async {
      when(() => repository.createTimeOff(any())).thenAnswer(
        (_) async =>
            const Failure(ConflictFailure(code: ConflictCodes.staffInactive)),
      );
      final viewModel = await loaded()
        ..openForm()
        ..edit((_) => _vacation);
      final result = await viewModel.commit();
      expect(result.isFailure, isTrue);
      final form = shown(viewModel).form!;
      expect(form.saving, isFalse);
      expect(form.draft, _vacation);
      expect(form.issues, {TimeOffIssue.staffInactive});
      when(() => repository.createTimeOff(any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: ConflictCodes.invalidTimeOffRange),
        ),
      );
      viewModel.edit((d) => d);
      await viewModel.commit();
      expect(
        shown(viewModel).form!.issues,
        contains(TimeOffIssue.endBeforeStart),
      );
      expect(analytics.events, isEmpty);
    });

    test('a form with issues is not sent', () async {
      final viewModel = await loaded()
        ..openForm();
      expect(await viewModel.commit(), isA<Failure<void>>());
      verifyNever(() => repository.createTimeOff(any()));
    });

    test('a second tap while saving does nothing (rule 13)', () async {
      final gate = Completer<Result<String>>();
      when(() => repository.createTimeOff(any()))
          .thenAnswer((_) => gate.future);
      final viewModel = await loaded()
        ..openForm()
        ..edit((_) => _vacation);
      final first = viewModel.commit();
      expect(viewModel.busy, isTrue);
      expect(await viewModel.commit(), isA<Failure<void>>());
      expect(viewModel.prepare(), isNull);
      viewModel
        ..edit((d) => d.copyWith(reason: 'outro'))
        ..closeForm()
        ..setFilter('ju');
      expect(shown(viewModel).form?.draft.reason, 'viagem');
      gate.complete(const Success('new'));
      await first;
      verify(() => repository.createTimeOff(any())).called(1);
    });
  });

  group('cancelling', () {
    test('one already begun ends only the rest', () async {
      when(() => repository.cancelTimeOff('now'))
          .thenAnswer((_) async => const Success(null));
      final viewModel = await loaded();
      final cancelling = viewModel.cancel('now');
      expect(shown(viewModel).busyId, 'now');
      await cancelling;
      expect(shown(viewModel).notice, TimeOffNotice.ended);
      expect(shown(viewModel).busyId, isNull);
    });

    test('one ahead is cancelled; a failure is said', () async {
      when(() => repository.cancelTimeOff('later'))
          .thenAnswer((_) async => const Success(null));
      final viewModel = await loaded();
      await viewModel.cancel('later');
      expect(shown(viewModel).notice, TimeOffNotice.cancelled);
      when(() => repository.cancelTimeOff('later'))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      await viewModel.cancel('later');
      expect(shown(viewModel).failure, isA<NetworkFailure>());
      expect(shown(viewModel).notice, isNull);
      await viewModel.cancel('gone');
      verify(() => repository.cancelTimeOff('later')).called(2);
    });

    test('without can_manage_time_off nothing is cancelled', () async {
      when(() => repository.load(_salon)).thenAnswer(
        (_) async =>
            Success(boardSchedule(canManageTimeOff: false, timeOff: _timeOff)),
      );
      final viewModel = await loaded();
      await viewModel.cancel('later');
      verifyNever(() => repository.cancelTimeOff(any()));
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
    expect(viewModel.state, const TimeOffState.loading());
    expect(WeekHours.closed.isEmpty, isTrue);
  });
}
