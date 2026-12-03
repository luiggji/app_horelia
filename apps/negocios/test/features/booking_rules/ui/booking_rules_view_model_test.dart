import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/domain/repositories/booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_state.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../booking_rules_fixtures.dart';

class _MockRepository extends Mock implements BookingRulesRepository;

void main() {
  late _MockRepository repository;
  late RecordingAnalytics analytics;

  setUpAll(() => registerFallbackValue(defaultRules));

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalytics();
  });

  BookingRulesViewModel build() =>
      BookingRulesViewModel(repository, analytics, establishmentId: 'e');

  final form = RulesForm.of(bookingRules());

  void loads([BookingRules? rules]) =>
      when(() => repository.load('e'))
          .thenAnswer((_) async => Success(rules ?? bookingRules()));

  group('open', () {
    blocTest<BookingRulesViewModel, BookingRulesState>(
      'loading, then the rules as saved',
      setUp: loads,
      build: build,
      act: (vm) => vm.open(),
      expect: () => [
        const BookingRulesState.loading(),
        BookingRulesState.editing(form),
      ],
      verify: (vm) {
        expect(vm.dirty, isFalse);
        expect(vm.busy, isFalse);
      },
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'offline is a failure, never "não existe"; retry reads again',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) => vm.retry(),
      expect: () => [
        const BookingRulesState.loading(),
        const BookingRulesState.failure(NetworkFailure()),
      ],
      verify: (vm) => expect(vm.form, isNull),
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'a salon not hers',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => const Failure(NotFoundFailure())),
      build: build,
      act: (vm) => vm.open(),
      skip: 1,
      expect: () => [const BookingRulesState.failure(NotFoundFailure())],
    );
  });

  group('editing', () {
    blocTest<BookingRulesViewModel, BookingRulesState>(
      'a number, the switch and "Voltar ao padrão"',
      build: build,
      seed: () => BookingRulesState.editing(form),
      act: (vm) => vm
        ..setNumber(BookingRule.freeCancel, 48)
        ..setNoPreference(enabled: false)
        ..resetToDefault(BookingRule.minAdvance)
        ..resetToDefault(BookingRule.noPreference),
      expect: () => [
        BookingRulesState.editing(
          form.copyWith(numbers: {...form.numbers, BookingRule.freeCancel: 48}),
        ),
        BookingRulesState.editing(
          form.copyWith(
            numbers: {...form.numbers, BookingRule.freeCancel: 48},
            noPreference: false,
          ),
        ),
        BookingRulesState.editing(
          form.copyWith(
            numbers: {
              ...form.numbers,
              BookingRule.freeCancel: 48,
              BookingRule.minAdvance: 30,
            },
            noPreference: false,
          ),
        ),
        BookingRulesState.editing(
          form.copyWith(
            numbers: {
              ...form.numbers,
              BookingRule.freeCancel: 48,
              BookingRule.minAdvance: 30,
            },
          ),
        ),
      ],
      verify: (vm) => expect(vm.dirty, isTrue),
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'only to consult: nothing changes',
      build: build,
      seed: () =>
          BookingRulesState.editing(RulesForm.of(bookingRules(canEdit: false))),
      act: (vm) => vm
        ..setNumber(BookingRule.horizon, 90)
        ..requestSave(),
      expect: () => <BookingRulesState>[],
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'nothing to save or to reset while loading',
      build: build,
      act: (vm) => vm
        ..resetToDefault(BookingRule.horizon)
        ..discard()
        ..requestSave()
        ..cancelSave(),
      expect: () => <BookingRulesState>[],
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      '"Descartar mudanças" goes back to what is saved',
      build: build,
      seed: () => BookingRulesState.editing(
        form.copyWith(numbers: {...form.numbers, BookingRule.horizon: 90}),
        errors: {BookingRule.horizon},
      ),
      act: (vm) => vm.discard(),
      expect: () => [BookingRulesState.editing(form)],
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'saving without changes does nothing',
      build: build,
      seed: () => BookingRulesState.editing(form),
      act: (vm) => vm.requestSave(),
      expect: () => <BookingRulesState>[],
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'out of the limits: told before saving, nothing sent; '
      'fixing it clears the error',
      build: build,
      seed: () => BookingRulesState.editing(
        form.copyWith(
          numbers: {
            ...form.numbers,
            BookingRule.horizon: 400,
            BookingRule.slotStep: null,
          },
        ),
      ),
      act: (vm) => vm
        ..requestSave()
        ..setNumber(BookingRule.horizon, 90),
      expect: () => [
        BookingRulesState.editing(
          form.copyWith(
            numbers: {
              ...form.numbers,
              BookingRule.horizon: 400,
              BookingRule.slotStep: null,
            },
          ),
          errors: {BookingRule.horizon, BookingRule.slotStep},
        ),
        BookingRulesState.editing(
          form.copyWith(
            numbers: {
              ...form.numbers,
              BookingRule.horizon: 90,
              BookingRule.slotStep: null,
            },
          ),
          errors: {BookingRule.slotStep},
        ),
      ],
      verify: (_) => verifyNever(() => repository.save(any(), any(), any())),
    );
  });

  group('saving', () {
    final changed = form.copyWith(
      numbers: {...form.numbers, BookingRule.freeCancel: 48},
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      '"Vale para os agendamentos novos" first; "Voltar" sends nothing',
      build: build,
      seed: () => BookingRulesState.editing(changed),
      act: (vm) => vm
        ..requestSave()
        ..cancelSave(),
      expect: () => [
        BookingRulesState.confirming(changed),
        BookingRulesState.editing(changed),
      ],
      verify: (_) => verifyNever(() => repository.save(any(), any(), any())),
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'confirmed: locked, only what changed is sent once, the event names '
      'the rule',
      setUp: () => when(() => repository.save('e', any(), any())).thenAnswer(
        (invocation) async =>
            Success(invocation.positionalArguments[1] as BookingRuleValues),
      ),
      build: build,
      seed: () => BookingRulesState.confirming(changed),
      act: (vm) async {
        final first = vm.confirmSave();
        expect(vm.busy, isTrue);
        // A double tap while it sends does nothing (rule 13).
        await vm.confirmSave();
        await first;
      },
      expect: () => [
        BookingRulesState.saving(changed),
        BookingRulesState.editing(
          RulesForm.of(
            bookingRules().withValues(
              bookingRules().values.withNumber(BookingRule.freeCancel, 48),
            ),
          ),
          saved: true,
        ),
      ],
      verify: (_) {
        verify(() => repository.save('e', any(), [BookingRule.freeCancel]))
            .called(1);
        expect(analytics.described, [
          'booking_rules_saved {rules: free_cancel_hours}',
        ]);
      },
    );

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'a refusal points at its rule and keeps what she typed',
      setUp: () => when(() => repository.save('e', any(), any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(
            code: ConflictCodes.invalidBookingRule,
            detail: 'free_cancel_hours',
          ),
        ),
      ),
      build: build,
      seed: () => BookingRulesState.confirming(changed),
      act: (vm) => vm.confirmSave(),
      skip: 1,
      expect: () => [
        BookingRulesState.editing(changed, errors: {BookingRule.freeCancel}),
      ],
      verify: (_) => expect(analytics.events, isEmpty),
    );

    for (final failure in <AppFailure>[
      const NetworkFailure(),
      const UnauthenticatedFailure(),
      const PermissionFailure(),
      const ConflictFailure(code: ConflictCodes.establishmentClosed),
    ]) {
      blocTest<BookingRulesViewModel, BookingRulesState>(
        '${failure.runtimeType} keeps the form and says why',
        setUp: () =>
            when(() => repository.save('e', any(), any()))
                .thenAnswer((_) async => Failure(failure)),
        build: build,
        seed: () => BookingRulesState.confirming(changed),
        act: (vm) => vm.confirmSave(),
        skip: 1,
        expect: () => [BookingRulesState.editing(changed, failure: failure)],
      );
    }

    blocTest<BookingRulesViewModel, BookingRulesState>(
      'closed while sending: nothing after',
      setUp: () {
        final answer = Completer<Result<BookingRuleValues>>();
        when(() => repository.save('e', any(), any()))
            .thenAnswer((_) => answer.future);
        addTearDown(() => answer.complete(const Success(defaultRules)));
      },
      build: build,
      seed: () => BookingRulesState.confirming(changed),
      act: (vm) {
        unawaited(vm.confirmSave());
        return vm.close();
      },
      expect: () => [BookingRulesState.saving(changed)],
    );
  });

  test('ruleOf reads only invalid_booking_rule', () {
    expect(
      BookingRulesViewModel.ruleOf(
        const ConflictFailure(
          code: ConflictCodes.invalidBookingRule,
          detail: 'horizon_days',
        ),
      ),
      BookingRule.horizon,
    );
    expect(
      BookingRulesViewModel.ruleOf(
        const ConflictFailure(code: 'other', detail: 'horizon_days'),
      ),
      isNull,
    );
    expect(BookingRulesViewModel.ruleOf(const NetworkFailure()), isNull);
  });
}
