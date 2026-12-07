import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/domain/repositories/summary_repository.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_state.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements SummaryRepository;

const _december = SummaryMonth(2026, 12);
const _november = SummaryMonth(2026, 11);

SalonSummary _summary(int booked) =>
    SalonSummary(activeStaff: 2, numbers: MonthNumbers(booked: booked));

// Spec 010, T085: NGW-36 loads, changes the month (rule 14), turns an
// invalid month into the current one and tells the team it is the owner's.
void main() {
  setUpAll(() => registerFallbackValue(_december));

  late _MockRepository repository;

  setUp(() => repository = _MockRepository());

  SummaryViewModel build() => SummaryViewModel(
    repository,
    establishmentId: 'salon',
    currentMonth: _december,
  );

  void answer(SummaryMonth month, Result<SalonSummary> result) =>
      when(() => repository.get('salon', month))
          .thenAnswer((_) async => result);

  blocTest<SummaryViewModel, SummaryState>(
    'opens the current month without one in the address',
    setUp: () => answer(_december, Success(_summary(40))),
    build: build,
    act: (viewModel) => viewModel.open(null),
    expect: () => [
      const SummaryState.loading(_december),
      SummaryState.ready(_december, _summary(40)),
    ],
  );

  blocTest<SummaryViewModel, SummaryState>(
    'the month before keeps the numbers on screen while it reads; '
    'never a month after the current one',
    setUp: () {
      answer(_december, Success(_summary(40)));
      answer(_november, Success(_summary(3)));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open(_december);
      await viewModel.next();
      await viewModel.previous();
      await viewModel.next();
    },
    expect: () => [
      const SummaryState.loading(_december),
      SummaryState.ready(_december, _summary(40)),
      SummaryState.loading(_november, kept: _summary(40)),
      SummaryState.ready(_november, _summary(3)),
      SummaryState.loading(_december, kept: _summary(3)),
      SummaryState.ready(_december, _summary(40)),
    ],
  );

  blocTest<SummaryViewModel, SummaryState>(
    'an answer for a month already left is dropped',
    setUp: () {
      final slow = Completer<Result<SalonSummary>>();
      when(() => repository.get('salon', _december))
          .thenAnswer((_) => slow.future);
      answer(_november, Success(_summary(3)));
      addTearDown(() => slow.complete(Success(_summary(40))));
    },
    build: build,
    act: (viewModel) async {
      unawaited(viewModel.open(_december));
      await viewModel.previous();
    },
    expect: () => [
      const SummaryState.loading(_december),
      const SummaryState.loading(_november),
      SummaryState.ready(_november, _summary(3)),
    ],
  );

  blocTest<SummaryViewModel, SummaryState>(
    'a month the database refuses becomes the current one',
    setUp: () {
      answer(
        const SummaryMonth(2025, 1),
        const Failure(ConflictFailure(code: ConflictCodes.invalidMonth)),
      );
      answer(_december, Success(_summary(40)));
    },
    build: build,
    act: (viewModel) => viewModel.open(const SummaryMonth(2025, 1)),
    expect: () => [
      const SummaryState.loading(SummaryMonth(2025, 1)),
      const SummaryState.loading(_december),
      SummaryState.ready(_december, _summary(40)),
    ],
  );

  blocTest<SummaryViewModel, SummaryState>(
    "the team hears it is the owner's",
    setUp: () {
      answer(_december, const Failure(PermissionFailure()));
      answer(_november, const Failure(PermissionFailure()));
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open(null);
      await viewModel.previous();
    },
    expect: () => [
      const SummaryState.loading(_december),
      const SummaryState.ownerOnly(),
      const SummaryState.loading(_november),
      const SummaryState.ownerOnly(),
    ],
  );

  blocTest<SummaryViewModel, SummaryState>(
    'a failure keeps the month to try again',
    setUp: () {
      var calls = 0;
      when(() => repository.get('salon', _november)).thenAnswer(
        (_) async => calls++ == 0
            ? const Failure(NetworkFailure())
            : Success(_summary(3)),
      );
    },
    build: build,
    act: (viewModel) async {
      await viewModel.open(_november);
      await viewModel.retry();
    },
    expect: () => [
      const SummaryState.loading(_november),
      const SummaryState.failure(_november, NetworkFailure()),
      const SummaryState.loading(_november),
      SummaryState.ready(_november, _summary(3)),
    ],
  );
}
