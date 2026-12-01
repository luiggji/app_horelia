import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

class _MockAuth extends Mock implements AuthRepository;

void main() {
  late _MockAppointments appointments;
  late _MockAuth auth;
  late StreamController<AuthSession> sessions;
  late StreamController<void> changes;

  const upcoming = AppointmentsTab.upcoming;
  const past = AppointmentsTab.past;

  setUp(() {
    appointments = _MockAppointments();
    auth = _MockAuth();
    sessions = StreamController<AuthSession>.broadcast();
    changes = StreamController<void>.broadcast();
    when(() => auth.watchSession()).thenAnswer((_) => sessions.stream);
    when(() => appointments.watchChanges()).thenAnswer((_) => changes.stream);
    when(() => appointments.upcoming())
        .thenAnswer((_) async => Success(upcomingList));
    when(() => appointments.past()).thenAnswer((_) async => Success(pastList));
  });

  tearDown(() async {
    await sessions.close();
    await changes.close();
  });

  AppointmentsViewModel build({AppointmentsTab tab = upcoming}) =>
      AppointmentsViewModel(appointments, auth, tab: tab);

  final showingUpcoming = AppointmentsSuccess(
    tab: upcoming,
    upcoming: upcomingList,
  );
  final showingPast = AppointmentsSuccess(
    tab: past,
    upcoming: upcomingList,
    past: pastList,
  );

  test('starts before the first load, on the tab it was asked', () {
    final viewModel = build(tab: past);
    addTearDown(viewModel.close);

    expect(viewModel.state, const AppointmentsState.initial(tab: past));
  });

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'loads what is to come',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      showingUpcoming,
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'is empty with nothing booked and nothing on the waitlist',
    setUp: () =>
        when(() => appointments.upcoming())
            .thenAnswer((_) async => const Success(UpcomingAppointments())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      AppointmentsState.loading(tab: upcoming),
      AppointmentsState.empty(tab: upcoming),
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'says a guest has to sign in, on both tabs',
    setUp: () =>
        when(() => appointments.upcoming())
            .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectTab(past);
    },
    expect: () => const [
      AppointmentsState.loading(tab: upcoming),
      AppointmentsState.guest(tab: upcoming),
      AppointmentsState.guest(tab: past),
    ],
    verify: (_) => verifyNever(() => appointments.past()),
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'shows the failure and tries again',
    setUp: () {
      var calls = 0;
      when(() => appointments.upcoming()).thenAnswer(
        (_) async => calls++ == 0
            ? const Failure(NetworkFailure())
            : Success(upcomingList),
      );
    },
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.load();
    },
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      const AppointmentsState.failure(tab: upcoming, failure: NetworkFailure()),
      const AppointmentsState.loading(tab: upcoming),
      showingUpcoming,
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'loads the other tab the first time and remembers both',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.selectTab(past);
      await viewModel.selectTab(past);
      await viewModel.selectTab(upcoming);
    },
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      showingUpcoming,
      const AppointmentsState.loading(tab: past),
      showingPast,
      showingPast.copyWith(tab: upcoming),
    ],
    verify: (_) {
      verify(() => appointments.upcoming()).called(1);
      verify(() => appointments.past()).called(1);
    },
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'the past tab is empty without a visit',
    setUp: () =>
        when(() => appointments.past())
            .thenAnswer((_) async => const Success([])),
    build: () => build(tab: past),
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      AppointmentsState.loading(tab: past),
      AppointmentsState.empty(tab: past),
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'drops a list that arrives after she moved to the other tab',
    setUp: () {
      final slow = Completer<Result<UpcomingAppointments>>();
      when(() => appointments.upcoming()).thenAnswer((_) => slow.future);
      addTearDown(() => slow.complete(Success(upcomingList)));
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.load());
      await viewModel.selectTab(past);
    },
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      const AppointmentsState.loading(tab: past),
      AppointmentsState.success(tab: past, past: pastList),
    ],
  );

  group('confirming her presence', () {
    final confirmed = friday.copyWith(
      status: AppointmentStatus.attendanceConfirmed,
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'marks the card while it confirms and shows the new status',
      setUp: () =>
          when(() => appointments.confirmAttendance(friday.id))
              .thenAnswer((_) async => Success(confirmed)),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.confirmAttendance(friday.id);
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(confirmingId: friday.id),
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList.copyWith(appointments: [confirmed, tuesday]),
        ),
      ],
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'keeps the list and says why it failed',
      setUp: () =>
          when(() => appointments.confirmAttendance(friday.id))
              .thenAnswer((_) async => const Failure(ServerFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.confirmAttendance(friday.id);
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(confirmingId: friday.id),
        showingUpcoming.copyWith(actionFailure: const ServerFailure()),
      ],
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'keeps the card marked while she looks at the other tab',
      setUp: () {
        final answer = Completer<Result<Appointment>>();
        when(() => appointments.confirmAttendance(friday.id))
            .thenAnswer((_) => answer.future);
        addTearDown(() => answer.complete(Success(confirmed)));
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        unawaited(viewModel.confirmAttendance(friday.id));
        await viewModel.selectTab(past);
        await viewModel.selectTab(upcoming);
        // A second tap while the first is on its way is ignored.
        await viewModel.confirmAttendance(friday.id);
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(confirmingId: friday.id),
        const AppointmentsState.loading(tab: past),
        showingPast.copyWith(confirmingId: friday.id),
        showingPast.copyWith(tab: upcoming, confirmingId: friday.id),
      ],
      verify: (_) =>
          verify(() => appointments.confirmAttendance(friday.id)).called(1),
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'keeps the card marked when the list refreshes meanwhile',
      setUp: () {
        final answer = Completer<Result<Appointment>>();
        when(() => appointments.confirmAttendance(friday.id))
            .thenAnswer((_) => answer.future);
        addTearDown(() => answer.complete(Success(confirmed)));
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        unawaited(viewModel.confirmAttendance(friday.id));
        when(() => appointments.upcoming()).thenAnswer(
          (_) async => Success(upcomingList.copyWith(waitlist: const [])),
        );
        changes.add(null);
        await pumpEventQueue();
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(confirmingId: friday.id),
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList.copyWith(waitlist: const []),
          confirmingId: friday.id,
        ),
      ],
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'does nothing before the list is there',
      build: build,
      act: (viewModel) => viewModel.confirmAttendance(friday.id),
      expect: () => const <AppointmentsState>[],
      verify: (_) => verifyNever(() => appointments.confirmAttendance(any())),
    );
  });

  group('leaving the waitlist', () {
    blocTest<AppointmentsViewModel, AppointmentsState>(
      'takes the day off the list',
      setUp: () =>
          when(() => appointments.leaveWaitlist(saturday.id))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        expect(await viewModel.leaveWaitlist(saturday.id), isNull);
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(leavingId: saturday.id),
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList.copyWith(waitlist: const []),
        ),
      ],
    );

    blocTest<AppointmentsViewModel, AppointmentsState>(
      'answers with the failure and keeps the list',
      setUp: () =>
          when(() => appointments.leaveWaitlist(saturday.id))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        expect(
          await viewModel.leaveWaitlist(saturday.id),
          const NetworkFailure(),
        );
      },
      skip: 2,
      expect: () => [
        showingUpcoming.copyWith(leavingId: saturday.id),
        showingUpcoming,
      ],
    );

    test('holds the list and leaves once on a double tap (rule 13)', () async {
      final leaving = Completer<Result<void>>();
      when(() => appointments.leaveWaitlist(saturday.id))
          .thenAnswer((_) => leaving.future);
      final viewModel = build();
      addTearDown(viewModel.close);
      await viewModel.load();

      final first = viewModel.leaveWaitlist(saturday.id);
      expect(await viewModel.leaveWaitlist(saturday.id), isNull);
      expect(viewModel.state, showingUpcoming.copyWith(leavingId: saturday.id));
      leaving.complete(const Success(null));
      expect(await first, isNull);

      verify(() => appointments.leaveWaitlist(saturday.id)).called(1);
      expect(
        viewModel.state,
        AppointmentsState.success(
          tab: upcoming,
          upcoming: upcomingList.copyWith(waitlist: const []),
        ),
      );
    });
  });

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'loads again, without the loading state, when an appointment changes',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      when(() => appointments.upcoming()).thenAnswer(
        (_) async => Success(upcomingList.copyWith(appointments: [tuesday])),
      );
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    skip: 2,
    expect: () => [
      AppointmentsState.success(
        tab: upcoming,
        upcoming: upcomingList.copyWith(appointments: [tuesday]),
      ),
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'a change before anything loaded asks for nothing',
    build: build,
    act: (viewModel) async {
      changes.add(null);
      await Future<void>.delayed(Duration.zero);
    },
    expect: () => const <AppointmentsState>[],
    verify: (_) => verifyNever(() => appointments.upcoming()),
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'shows the lists of who is signed in now, not of who was before',
    setUp: () {
      // The first answer (the account that left) comes after the session
      // changed; the second is of the account that came in.
      final first = Completer<Result<UpcomingAppointments>>();
      final other = upcomingList.copyWith(waitlist: const []);
      var calls = 0;
      when(() => appointments.upcoming()).thenAnswer((_) {
        if (calls++ == 0) return first.future;
        return Future(() {
          first.complete(Success(upcomingList));
          return Future.delayed(
            const Duration(milliseconds: 1),
            () => Success(other),
          );
        });
      });
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.load());
      sessions.add(AuthSession.signedIn);
      await Future<void>.delayed(const Duration(milliseconds: 10));
    },
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      AppointmentsState.success(
        tab: upcoming,
        upcoming: upcomingList.copyWith(waitlist: const []),
      ),
    ],
  );

  blocTest<AppointmentsViewModel, AppointmentsState>(
    'starts over when who is signed in changes',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      sessions.add(AuthSession.guest);
      await Future<void>.delayed(Duration.zero);
    },
    skip: 2,
    expect: () => [
      const AppointmentsState.loading(tab: upcoming),
      showingUpcoming,
    ],
    verify: (_) => verify(() => appointments.upcoming()).called(2),
  );
}
