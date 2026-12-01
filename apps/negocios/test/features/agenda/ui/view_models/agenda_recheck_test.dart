import 'dart:async';

import 'package:fake_async/fake_async.dart';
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

/// T136, finding 4: a tab left open fetches the agenda again on the clock
/// and when it comes back, so a person taken off the salon stops seeing it.
void main() {
  final now = DateTime.utc(2026, 11, 27, 17, 20);
  const every = Duration(minutes: 5);
  const debounce = Duration(milliseconds: 10);
  late _MockRepository repository;
  late List<Result<SalonAgenda>> answers;
  late int calls;
  final full = agendaOf();

  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  setUp(() {
    repository = _MockRepository();
    calls = 0;
    answers = [];
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async {
      final index = calls++;
      return index < answers.length ? answers[index] : Success(full);
    });
  });

  AgendaViewModel build() => AgendaViewModel(
    repository,
    establishmentId: salonId,
    clock: FixedClock(now),
    debounce: debounce,
  );

  test('the default is every five minutes', () {
    expect(
      AgendaViewModel(repository, establishmentId: salonId).recheckEvery,
      const Duration(minutes: 5),
    );
  });

  test('a visible tab fetches again every five minutes, with no signal', () {
    fakeAsync((async) {
      final vm = build();
      unawaited(vm.open());
      async.flushMicrotasks();
      expect(calls, 1);
      async.elapse(every - const Duration(seconds: 1));
      expect(calls, 1);
      async.elapse(const Duration(seconds: 1));
      expect(calls, 2);
      async.elapse(every);
      expect(calls, 3);
      expect(vm.state, isA<AgendaSuccess>());
      unawaited(vm.close());
      async.flushMicrotasks();
      expect(async.periodicTimerCount, 0);
    });
  });

  test('a hidden tab stops; coming back fetches at once and on the clock '
      'again', () {
    fakeAsync((async) {
      final vm = build();
      unawaited(vm.open());
      async.flushMicrotasks();
      vm.hidden();
      async.elapse(every * 3);
      expect(calls, 1);
      expect(async.periodicTimerCount, 0);
      vm.resumed();
      async.elapse(debounce);
      expect(calls, 2);
      async.elapse(every);
      expect(calls, 3);
      // Coming back twice does not start a second clock.
      vm.resumed();
      async.elapse(debounce);
      expect(async.periodicTimerCount, 1);
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });

  test('access taken away while open: the agenda goes and the screen is '
      'told to leave; no more fetching', () {
    fakeAsync((async) {
      answers = [Success(full), const Failure(PermissionFailure())];
      final vm = build();
      final states = <AgendaState>[];
      final sub = vm.stream.listen(states.add);
      unawaited(vm.open());
      async
        ..flushMicrotasks()
        ..elapse(every);
      expect(states.last, const AgendaState.noPermission(lostWhileOpen: true));
      expect(async.periodicTimerCount, 0);
      async.elapse(every * 2);
      expect(calls, 2);
      unawaited(sub.cancel());
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });

  test('coming back to the tab finds the access gone too', () {
    fakeAsync((async) {
      answers = [Success(full), const Failure(PermissionFailure())];
      final vm = build();
      unawaited(vm.open());
      async.flushMicrotasks();
      vm
        ..hidden()
        ..resumed();
      async.elapse(debounce);
      expect(vm.state, const AgendaState.noPermission(lostWhileOpen: true));
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });

  test('access refused when opening is not "lost while open"', () {
    fakeAsync((async) {
      answers = [const Failure(PermissionFailure())];
      final vm = build();
      unawaited(vm.open());
      async.flushMicrotasks();
      expect(vm.state, const AgendaState.noPermission());
      expect(async.periodicTimerCount, 0);
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });

  test('a session the server refused on a refresh clears the agenda', () {
    fakeAsync((async) {
      answers = [Success(full), const Failure(UnauthenticatedFailure())];
      final vm = build();
      unawaited(vm.open());
      async
        ..flushMicrotasks()
        ..elapse(every);
      expect(
        vm.state,
        isA<AgendaFailure>().having(
          (state) => state.failure,
          'failure',
          isA<UnauthenticatedFailure>(),
        ),
      );
      expect(async.periodicTimerCount, 0);
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });

  test('no connection on the clock keeps the agenda, and the clock goes '
      'on', () {
    fakeAsync((async) {
      answers = [Success(full), const Failure(NetworkFailure())];
      final vm = build();
      unawaited(vm.open());
      async
        ..flushMicrotasks()
        ..elapse(every);
      expect(
        vm.state,
        isA<AgendaSuccess>().having(
          (state) => state.offlineSince,
          'offlineSince',
          now,
        ),
      );
      async.elapse(every);
      expect(calls, 3);
      unawaited(vm.close());
      async.flushMicrotasks();
    });
  });
}
