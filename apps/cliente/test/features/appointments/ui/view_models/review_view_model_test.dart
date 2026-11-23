import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';

class _MockAppointments extends Mock implements AppointmentsRepository;

void main() {
  late _MockAppointments appointments;

  setUp(() => appointments = _MockAppointments());

  ReviewViewModel build({Appointment? known}) =>
      ReviewViewModel(appointments, done.id, appointment: known);

  final rating = ReviewState.success(appointment: done);
  final reviewed = done.copyWith(rating: 5);

  test('starts before the appointment is known', () {
    final viewModel = build(known: done);
    addTearDown(viewModel.close);

    expect(viewModel.state, const ReviewState.initial());
  });

  blocTest<ReviewViewModel, ReviewState>(
    'opens with no star chosen',
    build: () => build(known: done),
    act: (viewModel) => viewModel.load(),
    expect: () => [rating],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'loads the appointment when it opens by itself',
    setUp: () =>
        when(() => appointments.get(done.id))
            .thenAnswer((_) async => Success(done)),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => [const ReviewState.loading(), rating],
  );

  group('when there is nothing to rate', () {
    blocTest<ReviewViewModel, ReviewState>(
      'a visit she already rated does not open the form again',
      setUp: () =>
          when(() => appointments.get(done.id))
              .thenAnswer((_) async => Success(rated)),
      build: build,
      // A link, or the "Como foi?" notification tapped a second time.
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const ReviewState.loading(),
        ReviewState.unavailable(appointment: rated),
      ],
    );

    blocTest<ReviewViewModel, ReviewState>(
      'an appointment still to come or cancelled does not either',
      build: () => build(known: friday),
      act: (viewModel) async {
        await viewModel.load();
        viewModel.setRating(5);
        await viewModel.submit();
      },
      expect: () => [ReviewState.unavailable(appointment: friday)],
      verify: (_) => verifyNever(
        () => appointments.review(any(), rating: any(named: 'rating')),
      ),
    );

    blocTest<ReviewViewModel, ReviewState>(
      'a review refused because it is not possible anymore stops asking',
      setUp: () =>
          when(
            () => appointments.review(
              done.id,
              rating: any(named: 'rating'),
              praises: any(named: 'praises'),
              text: any(named: 'text'),
            ),
          ).thenAnswer(
            (_) async => const Failure(
              ConflictFailure(code: AppointmentConflicts.invalidStatus),
            ),
          ),
      build: () => build(known: done),
      act: (viewModel) async {
        await viewModel.load();
        viewModel.setRating(4);
        await viewModel.submit();
      },
      skip: 3,
      expect: () => [ReviewState.unavailable(appointment: done)],
    );
  });

  blocTest<ReviewViewModel, ReviewState>(
    'shows why the appointment could not load',
    setUp: () =>
        when(() => appointments.get(done.id))
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      ReviewState.loading(),
      ReviewState.failure(NetworkFailure()),
    ],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'picks the stars and what she liked',
    build: () => build(known: done),
    act: (viewModel) async {
      viewModel
        ..setRating(5)
        ..togglePraise(ReviewPraise.result);
      await viewModel.load();
      viewModel
        ..setRating(4)
        ..togglePraise(ReviewPraise.result)
        ..togglePraise(ReviewPraise.service)
        ..togglePraise(ReviewPraise.result);
    },
    skip: 1,
    expect: () => [
      ReviewState.success(appointment: done, rating: 4),
      ReviewState.success(
        appointment: done,
        rating: 4,
        praises: const {ReviewPraise.result},
      ),
      ReviewState.success(
        appointment: done,
        rating: 4,
        praises: const {ReviewPraise.result, ReviewPraise.service},
      ),
      ReviewState.success(
        appointment: done,
        rating: 4,
        praises: const {ReviewPraise.service},
      ),
    ],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'sends the rating, the praises in the order of the screen and the text',
    setUp: () => when(
      () => appointments.review(
        done.id,
        rating: 5,
        praises: const [ReviewPraise.service, ReviewPraise.result],
        text: 'A Bianca foi caprichosa.',
      ),
    ).thenAnswer((_) async => Success(reviewed)),
    build: () => build(known: done),
    act: (viewModel) async {
      await viewModel.load();
      viewModel
        ..setRating(5)
        ..togglePraise(ReviewPraise.result)
        ..togglePraise(ReviewPraise.service);
      await viewModel.submit(text: '  A Bianca foi caprichosa. ');
    },
    skip: 4,
    expect: () => [
      ReviewState.success(
        appointment: done,
        rating: 5,
        praises: const {ReviewPraise.result, ReviewPraise.service},
        submitting: true,
      ),
      ReviewState.done(appointment: reviewed),
    ],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'sends no text when she wrote nothing',
    setUp: () =>
        when(() => appointments.review(done.id, rating: 3))
            .thenAnswer((_) async => Success(done.copyWith(rating: 3))),
    build: () => build(known: done),
    act: (viewModel) async {
      await viewModel.load();
      viewModel.setRating(3);
      await viewModel.submit(text: '   ');
    },
    skip: 3,
    expect: () => [ReviewState.done(appointment: done.copyWith(rating: 3))],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'keeps the form and says why sending failed',
    setUp: () =>
        when(() => appointments.review(done.id, rating: 5))
            .thenAnswer((_) async => const Failure(ServerFailure())),
    build: () => build(known: done),
    act: (viewModel) async {
      await viewModel.load();
      viewModel.setRating(5);
      await viewModel.submit();
    },
    skip: 3,
    expect: () => [
      ReviewState.success(
        appointment: done,
        rating: 5,
        failure: const ServerFailure(),
      ),
    ],
  );

  blocTest<ReviewViewModel, ReviewState>(
    'does not send without a star',
    build: () => build(known: done),
    act: (viewModel) async {
      await viewModel.submit();
      await viewModel.load();
      await viewModel.submit();
    },
    expect: () => [rating],
  );
}
