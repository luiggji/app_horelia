import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

void main() {
  late _MockNotificationsRepository repository;
  const saved = NotificationPreferences();
  const withMarketing = NotificationPreferences(marketing: true);
  const withEmail = NotificationPreferences(marketing: true, email: true);

  setUpAll(() => registerFallbackValue(saved));

  setUp(() {
    repository = _MockNotificationsRepository();
    when(() => repository.preferences())
        .thenAnswer((_) async => const Success(saved));
    when(() => repository.savePreferences(any())).thenAnswer(
      (invocation) async => Success(
        invocation.positionalArguments.single as NotificationPreferences,
      ),
    );
  });

  NotificationPreferencesViewModel build() =>
      NotificationPreferencesViewModel(repository);

  test('starts before the first load', () {
    final viewModel = build();
    addTearDown(viewModel.close);
    expect(viewModel.state, const NotificationPreferencesState.initial());
  });

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'loads what she chose',
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      NotificationPreferencesState.loading(),
      NotificationPreferencesState.success(saved),
    ],
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'shows the failure',
    setUp: () =>
        when(() => repository.preferences())
            .thenAnswer((_) async => const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) => viewModel.load(),
    expect: () => const [
      NotificationPreferencesState.loading(),
      NotificationPreferencesState.failure(NetworkFailure()),
    ],
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'changes at once and saves',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.change(withMarketing);
    },
    skip: 2,
    expect: () => const [NotificationPreferencesState.success(withMarketing)],
    verify: (_) =>
        verify(() => repository.savePreferences(withMarketing)).called(1),
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'goes back to what was saved, and says so, when saving fails',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      await viewModel.change(withMarketing);
      when(() => repository.savePreferences(any()))
          .thenAnswer((_) async => const Failure(ServerFailure()));
      await viewModel.change(withEmail);
    },
    skip: 2,
    expect: () => const [
      NotificationPreferencesState.success(withMarketing),
      NotificationPreferencesState.success(withEmail),
      NotificationPreferencesState.success(
        withMarketing,
        saveFailure: ServerFailure(),
      ),
    ],
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'only the latest of two quick changes decides what is on screen',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      final first = Completer<Result<NotificationPreferences>>();
      when(() => repository.savePreferences(withMarketing))
          .thenAnswer((_) => first.future);
      final slow = viewModel.change(withMarketing);
      await viewModel.change(withEmail);
      // The first answer comes late, as a failure: it must not undo the
      // second change.
      first.complete(const Failure(NetworkFailure()));
      await slow;
    },
    skip: 2,
    expect: () => const [
      NotificationPreferencesState.success(withMarketing),
      NotificationPreferencesState.success(withEmail),
    ],
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'a late success of an older change stays out of the screen',
    build: build,
    act: (viewModel) async {
      await viewModel.load();
      final first = Completer<Result<NotificationPreferences>>();
      when(() => repository.savePreferences(withMarketing))
          .thenAnswer((_) => first.future);
      final slow = viewModel.change(withMarketing);
      await viewModel.change(withEmail);
      first.complete(const Success(withMarketing));
      await slow;
    },
    skip: 2,
    expect: () => const [
      NotificationPreferencesState.success(withMarketing),
      NotificationPreferencesState.success(withEmail),
    ],
  );

  blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
    'changes nothing before the preferences load',
    build: build,
    act: (viewModel) => viewModel.change(withMarketing),
    expect: () => const <NotificationPreferencesState>[],
    verify: (_) => verifyNever(() => repository.savePreferences(any())),
  );
}
