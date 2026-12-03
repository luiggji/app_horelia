import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_state.dart';
import 'package:horelia_negocios/features/agenda/ui/view_models/agenda_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/agenda_fixtures.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

void main() {
  // Friday 27 November 2026, 14:20 in São Paulo.
  final now = DateTime.utc(2026, 11, 27, 17, 20);
  const today = SalonDate(2026, 11, 27);
  late _MockRepository repository;
  late StreamController<void> signals;
  final full = agendaOf();
  final empty = agendaOf(agendaJson(entries: const []));
  final professional = agendaOf(
    agendaJson(role: 'professional', viewerStaff: bia),
  );

  setUpAll(() {
    registerFallbackValue(today);
    registerFallbackValue(AgendaView.day);
  });

  setUp(() {
    repository = _MockRepository();
    signals = StreamController<void>.broadcast();
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => signals.stream);
  });
  tearDown(() => signals.close());

  void answer(Future<Result<SalonAgenda>> Function(Invocation call) body) =>
      when(
        () => repository.agenda(
          establishmentId: any(named: 'establishmentId'),
          from: any(named: 'from'),
          view: any(named: 'view'),
          staffMemberId: any(named: 'staffMemberId'),
        ),
      ).thenAnswer(body);

  AgendaViewModel build() => AgendaViewModel(
    repository,
    establishmentId: salonId,
    clock: FixedClock(now),
    debounce: const Duration(milliseconds: 10),
  );

  const day = AgendaQuery(date: today);

  blocTest<AgendaViewModel, AgendaState>(
    'opens today in the salon zone, with the skeleton first',
    setUp: () => answer((_) async => Success(full)),
    build: build,
    act: (vm) => vm.open(),
    expect: () => [
      const AgendaState.loading(day),
      AgendaState.success(query: day, agenda: full, now: now),
    ],
    verify: (_) => verify(
      () => repository.agenda(
        establishmentId: salonId,
        from: today,
        view: AgendaView.day,
      ),
    ).called(1),
  );

  blocTest<AgendaViewModel, AgendaState>(
    'nothing in the period is the empty state',
    setUp: () => answer((_) async => Success(empty)),
    build: build,
    act: (vm) => vm.open(),
    expect: () => [
      const AgendaState.loading(day),
      AgendaState.empty(query: day, agenda: empty, now: now),
    ],
  );

  blocTest<AgendaViewModel, AgendaState>(
    'the week asks from its Sunday; before and after move a week',
    setUp: () => answer((_) async => Success(full)),
    build: build,
    act: (vm) async {
      await vm.open(view: AgendaView.week);
      await vm.next();
      await vm.previous();
    },
    verify: (_) {
      verify(
        () => repository.agenda(
          establishmentId: salonId,
          from: const SalonDate(2026, 11, 22),
          view: AgendaView.week,
        ),
      ).called(2);
      verify(
        () => repository.agenda(
          establishmentId: salonId,
          from: const SalonDate(2026, 11, 29),
          view: AgendaView.week,
        ),
      ).called(1);
    },
  );

  blocTest<AgendaViewModel, AgendaState>(
    'changing the professional, the view or the day fetches again (rule 14)',
    setUp: () => answer((_) async => Success(full)),
    build: build,
    act: (vm) async {
      await vm.open();
      await vm.setStaff(ana);
      await vm.setStaff(ana);
      await vm.setView(AgendaView.week);
      await vm.openDay(today.plusDays(1), bia);
      await vm.goToToday();
    },
    verify: (vm) {
      final query = (vm.state as AgendaSuccess).query;
      expect(query.date, today);
      expect(query.staffMemberId, bia);
      expect(query.view, AgendaView.day);
      verify(
        () => repository.agenda(
          establishmentId: salonId,
          from: today,
          view: AgendaView.day,
          staffMemberId: ana,
        ),
      ).called(1);
    },
  );

  blocTest<AgendaViewModel, AgendaState>(
    'an answer for a choice already left is dropped',
    setUp: () {
      var call = 0;
      answer((_) async {
        final mine = ++call;
        // The first answer arrives after the second.
        await Future<void>.delayed(Duration(milliseconds: mine == 1 ? 30 : 1));
        return Success(mine == 1 ? empty : full);
      });
    },
    build: build,
    act: (vm) async {
      unawaited(vm.open());
      await Future<void>.delayed(const Duration(milliseconds: 5));
      await vm.next();
      await Future<void>.delayed(const Duration(milliseconds: 40));
    },
    verify: (vm) {
      final state = vm.state as AgendaSuccess;
      expect(state.query.date, today.plusDays(1));
      expect(state.agenda, same(full));
    },
  );

  blocTest<AgendaViewModel, AgendaState>(
    'the professional always gets her own agenda',
    setUp: () => answer((_) async => Success(professional)),
    build: build,
    act: (vm) => vm.open(staffMemberId: ana),
    verify: (vm) =>
        expect((vm.state as AgendaSuccess).query.staffMemberId, bia),
  );

  blocTest<AgendaViewModel, AgendaState>(
    'a link to a colleague, refused, opens her own instead',
    setUp: () => answer(
      (call) async => call.namedArguments[#staffMemberId] == ana
          ? const Failure(PermissionFailure())
          : Success(professional),
    ),
    build: build,
    act: (vm) => vm.open(staffMemberId: ana),
    verify: (vm) =>
        expect((vm.state as AgendaSuccess).query.staffMemberId, bia),
  );

  blocTest<AgendaViewModel, AgendaState>(
    'no permission, not found and a failure to open',
    setUp: () {
      var call = 0;
      answer(
        (_) async => switch (call++) {
          0 => const Failure(PermissionFailure()),
          1 => const Failure(NotFoundFailure()),
          _ => const Failure(NetworkFailure()),
        },
      );
    },
    build: build,
    act: (vm) async {
      await vm.open();
      await vm.open();
      await vm.open();
    },
    expect: () => [
      const AgendaState.loading(day),
      const AgendaState.noPermission(),
      const AgendaState.loading(day),
      const AgendaState.notFound(),
      const AgendaState.loading(day),
      const AgendaState.failure(query: day, failure: NetworkFailure()),
    ],
  );

  blocTest<AgendaViewModel, AgendaState>(
    'a signal fetches again after the wait, keeping the agenda on screen',
    setUp: () => answer((_) async => Success(full)),
    build: build,
    act: (vm) async {
      await vm.open();
      signals
        ..add(null)
        ..add(null);
      await Future<void>.delayed(const Duration(milliseconds: 30));
    },
    expect: () => [
      const AgendaState.loading(day),
      AgendaState.success(query: day, agenda: full, now: now),
    ],
    verify: (_) => verify(
      () => repository.agenda(
        establishmentId: salonId,
        from: today,
        view: AgendaView.day,
      ),
    ).called(2),
  );

  blocTest<AgendaViewModel, AgendaState>(
    'without connection the agenda stays, marked offline since the last data, '
    'until the link comes back',
    setUp: () {
      var call = 0;
      answer(
        (_) async => switch (call++) {
          1 => const Failure(NetworkFailure()),
          _ => Success(full),
        },
      );
    },
    build: build,
    act: (vm) async {
      await vm.open();
      await vm.refresh();
      vm.resumed();
      await Future<void>.delayed(const Duration(milliseconds: 30));
    },
    expect: () => [
      const AgendaState.loading(day),
      AgendaState.success(query: day, agenda: full, now: now),
      AgendaState.success(
        query: day,
        agenda: full,
        now: now,
        offlineSince: now,
      ),
      AgendaState.success(query: day, agenda: full, now: now),
    ],
  );

  blocTest<AgendaViewModel, AgendaState>(
    'a refresh that fails for another reason keeps the agenda as it is',
    setUp: () {
      var call = 0;
      answer(
        (_) async => call++ == 0
            ? Success(full)
            : const Failure(ServerFailure(code: '500')),
      );
    },
    build: build,
    act: (vm) async {
      await vm.open();
      await vm.refresh();
    },
    expect: () => [
      const AgendaState.loading(day),
      AgendaState.success(query: day, agenda: full, now: now),
    ],
  );

  blocTest<AgendaViewModel, AgendaState>(
    'retry after a failure opens again',
    setUp: () {
      var call = 0;
      answer(
        (_) async =>
            call++ == 0 ? const Failure(NetworkFailure()) : Success(full),
      );
    },
    build: build,
    act: (vm) async {
      await vm.open();
      await vm.retry();
    },
    expect: () => [
      const AgendaState.loading(day),
      const AgendaState.failure(query: day, failure: NetworkFailure()),
      const AgendaState.loading(day),
      AgendaState.success(query: day, agenda: full, now: now),
    ],
  );

  test(
    'the block form starts at the next quarter of an hour, for one hour',
    () async {
      answer((_) async => Success(professional));
      final vm = build();
      addTearDown(vm.close);
      await vm.open();
      final form = vm.blockFormFor(today, null);
      expect(form.startMinute, 14 * 60 + 30);
      expect(form.endMinute, 15 * 60 + 30);
      expect(form.staffMemberId, bia);
      final tomorrow = vm.blockFormFor(today.plusDays(1), ana);
      expect(tomorrow.startMinute, 9 * 60);
      expect(tomorrow.staffMemberId, ana);
    },
  );

  // Midnight in the salon zone (UTC-3) is already the next day in UTC: the
  // day of the agenda and of the block form follow the salon (T149).
  group('around midnight of the salon', () {
    AgendaViewModel at(DateTime instant) => AgendaViewModel(
      repository,
      establishmentId: salonId,
      clock: FixedClock(instant),
      debounce: const Duration(milliseconds: 10),
    );

    test('at 23:50 of Friday, Saturday in UTC, today is Friday', () async {
      answer((_) async => Success(professional));
      final vm = at(DateTime.utc(2026, 11, 28, 2, 50));
      addTearDown(vm.close);
      expect(vm.today, today);
      await vm.open();
      expect((vm.state as AgendaSuccess).query.date, today);
      verify(
        () => repository.agenda(
          establishmentId: salonId,
          from: today,
          view: AgendaView.day,
        ),
      ).called(1);
      final saturday = vm.blockFormFor(today.plusDays(1), null);
      expect(saturday.startMinute, 9 * 60);
      expect(saturday.endMinute, 10 * 60);
    });

    // The start is the next quarter still to come, never one already gone
    // (block_in_past), and the end is midnight at most.
    for (final (time, utc, start, end) in [
      ('22:50', DateTime.utc(2026, 11, 28, 1, 50), 23 * 60, 24 * 60),
      ('23:10', DateTime.utc(2026, 11, 28, 2, 10), 23 * 60 + 15, 24 * 60),
      ('23:40', DateTime.utc(2026, 11, 28, 2, 40), 23 * 60 + 45, 24 * 60),
      ('23:45', DateTime.utc(2026, 11, 28, 2, 45), 23 * 60 + 45, 24 * 60),
    ]) {
      test('at $time the block form starts on a time still to come and ends '
          'at midnight at most', () {
        final vm = at(utc);
        addTearDown(vm.close);
        final form = vm.blockFormFor(today, bia);
        expect(form.startMinute, start);
        expect(form.endMinute, end);
      });
    }

    // From 23:46 no quarter is left today: the form opens tomorrow at the
    // hour of another day, in the salon zone (T149).
    for (final (time, utc) in [
      ('23:46', DateTime.utc(2026, 11, 28, 2, 46)),
      ('23:59', DateTime.utc(2026, 11, 28, 2, 59)),
    ]) {
      test('at $time of Friday the block form opens on Saturday at 09:00', () {
        final vm = at(utc);
        addTearDown(vm.close);
        expect(vm.today, today);
        final form = vm.blockFormFor(today, bia);
        expect(form.date, today.plusDays(1));
        expect(form.startMinute, 9 * 60);
        expect(form.endMinute, 10 * 60);
        expect(form.staffMemberId, bia);
      });
    }

    test('at 00:10 of Saturday "Hoje" goes to Saturday', () async {
      answer((_) async => Success(professional));
      final vm = at(DateTime.utc(2026, 11, 28, 3, 10));
      addTearDown(vm.close);
      await vm.open(date: today);
      await vm.goToToday();
      expect(vm.today, today.plusDays(1));
      expect((vm.state as AgendaSuccess).query.date, today.plusDays(1));
      expect(vm.blockFormFor(vm.today, bia).startMinute, 15);
    });
  });
}
