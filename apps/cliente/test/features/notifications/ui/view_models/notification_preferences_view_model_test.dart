import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_permission.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_analytics.dart';

class _Notifications extends Mock implements NotificationsRepository;

class _Push extends Mock implements PushRepository;

void main() {
  late _Notifications notifications;
  late _Push push;
  late RecordingAnalytics analytics;
  late StreamController<void> resumes;

  const saved = NotificationPreferences();
  const both = NotificationChannels(push: true, email: true);

  setUpAll(() {
    registerFallbackValue(PreferenceKey.push);
    registerFallbackValue(ReminderLead.hours24);
  });

  setUp(() {
    notifications = _Notifications();
    push = _Push();
    analytics = RecordingAnalytics();
    resumes = StreamController<void>.broadcast();
    when(() => notifications.preferences())
        .thenAnswer((_) async => const Success(saved));
    when(() => notifications.activeChannels())
        .thenAnswer((_) async => const Success(both));
    when(() => push.permission())
        .thenAnswer((_) async => const Success(PushPermission.granted));
    when(() => notifications.setPreference(any(), value: any(named: 'value')))
        .thenAnswer((invocation) async {
          final key = invocation.positionalArguments.first as PreferenceKey;
          final value = invocation.namedArguments[#value] as bool;
          return Success(saved.withValue(key, value: value));
        });
  });

  tearDown(() => resumes.close());

  NotificationPreferencesViewModel build() => NotificationPreferencesViewModel(
    notifications,
    push,
    resumes: () => resumes.stream,
    analytics: analytics,
  );

  NotificationPreferencesSuccess success(
    NotificationPreferences preferences, {
    bool showsPush = true,
    bool showsEmail = true,
    bool offOnDevice = false,
    Set<PreferenceKey> saving = const {},
    bool savingLead = false,
    AppFailure? saveFailure,
    bool settingsFailed = false,
    NotificationChannels? active,
  }) => NotificationPreferencesSuccess(
    preferences,
    showsPush: showsPush,
    showsEmail: showsEmail,
    offOnDevice: offOnDevice,
    saving: saving,
    savingLead: savingLead,
    saveFailure: saveFailure,
    settingsFailed: settingsFailed,
    activeChannels:
        active ??
        NotificationChannels(
          push: preferences.push && showsPush && !offOnDevice,
          email: preferences.email && showsEmail,
        ),
  );

  group('load', () {
    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'shows the switches of the channels Horélia turned on',
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationPreferencesState.loading(),
        success(saved),
      ],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'no push switch without push here (iPhone, web, no keys)',
      setUp: () => when(() => push.permission())
          .thenAnswer((_) async => const Success(PushPermission.unsupported)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationPreferencesState.loading(),
        success(saved, showsPush: false),
      ],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'no switch of a channel that is off or does not load',
      setUp: () =>
          when(() => notifications.activeChannels())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationPreferencesState.loading(),
        success(saved, showsPush: false, showsEmail: false),
      ],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'denied on the phone: off, with the notice (FR-016)',
      setUp: () =>
          when(() => push.permission())
              .thenAnswer((_) async => const Success(PushPermission.denied)),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationPreferencesState.loading(),
        success(saved, offOnDevice: true),
      ],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'a failure, and a guest, show the failure',
      setUp: () =>
          when(() => notifications.preferences())
              .thenAnswer((_) async => const Failure(UnauthenticatedFailure())),
      build: build,
      act: (viewModel) => viewModel.load(),
      expect: () => [
        const NotificationPreferencesState.loading(),
        const NotificationPreferencesState.failure(UnauthenticatedFailure()),
      ],
    );
  });

  group('a switch', () {
    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'shows at once, locked while it saves, then saved',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.toggle(PreferenceKey.waitlist, value: false);
      },
      skip: 2,
      expect: () => [
        success(
          saved.copyWith(waitlist: false),
          saving: {PreferenceKey.waitlist},
        ),
        success(saved.copyWith(waitlist: false)),
      ],
      verify: (_) {
        verify(
          () =>
              notifications.setPreference(PreferenceKey.waitlist, value: false),
        ).called(1);
        expect(analytics.described, [
          'push_preference_changed {key: waitlist_opening, value: false}',
        ]);
      },
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'a second tap while it saves changes nothing',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        final first = viewModel.toggle(PreferenceKey.email, value: false);
        await viewModel.toggle(PreferenceKey.email, value: true);
        await first;
      },
      verify: (viewModel) {
        verify(
          () => notifications.setPreference(any(), value: any(named: 'value')),
        ).called(1);
        expect(viewModel.state, success(saved.copyWith(email: false)));
      },
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      '"Como foi o atendimento" saves its own key (spec 007)',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.toggle(PreferenceKey.reviewInvitation, value: false);
      },
      skip: 2,
      expect: () => [
        success(
          saved.copyWith(reviewInvitation: false),
          saving: {PreferenceKey.reviewInvitation},
        ),
        success(saved.copyWith(reviewInvitation: false)),
      ],
      verify: (_) {
        verify(
          () => notifications.setPreference(
            PreferenceKey.reviewInvitation,
            value: false,
          ),
        ).called(1);
        expect(analytics.described, [
          'push_preference_changed {key: review_invitation, value: false}',
        ]);
      },
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      '"Como foi o atendimento" goes back when it fails',
      setUp: () => when(
        () => notifications.setPreference(any(), value: any(named: 'value')),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.toggle(PreferenceKey.reviewInvitation, value: false);
      },
      skip: 3,
      expect: () => [success(saved, saveFailure: const NetworkFailure())],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'a failure goes back, with the notice (FR-034)',
      setUp: () => when(
        () => notifications.setPreference(any(), value: any(named: 'value')),
      ).thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.toggle(PreferenceKey.push, value: false);
      },
      skip: 2,
      expect: () => [
        success(saved.copyWith(push: false), saving: {PreferenceKey.push}),
        success(saved, saveFailure: const NetworkFailure()),
      ],
      verify: (_) => expect(analytics.events, isEmpty),
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'the same value, or before loading, does nothing',
      build: build,
      act: (viewModel) async {
        await viewModel.toggle(PreferenceKey.push, value: false);
        await viewModel.load();
        await viewModel.toggle(PreferenceKey.push, value: true);
      },
      skip: 2,
      expect: () => <NotificationPreferencesState>[],
      verify: (_) => verifyNever(
        () => notifications.setPreference(any(), value: any(named: 'value')),
      ),
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'two switches save on their own',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await Future.wait([
          viewModel.toggle(PreferenceKey.push, value: false),
          viewModel.toggle(PreferenceKey.email, value: false),
        ]);
      },
      verify: (viewModel) => expect(
        viewModel.state,
        success(saved.copyWith(push: false, email: false)),
      ),
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'loading again waits while a switch saves',
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        final saving = viewModel.toggle(PreferenceKey.push, value: false);
        expect(viewModel.state.isSaving, isTrue);
        await viewModel.load();
        await saving;
      },
      verify: (_) => verify(() => notifications.preferences()).called(1),
    );
  });

  group('the lead of the reminder', () {
    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'saves, locked meanwhile',
      setUp: () => when(() => notifications.saveReminderLead(any())).thenAnswer(
        (_) async => const Success(
          NotificationPreferences(reminderLead: ReminderLead.hours2),
        ),
      ),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.changeReminderLead(ReminderLead.hours2);
        await viewModel.changeReminderLead(ReminderLead.hours2);
      },
      skip: 2,
      expect: () => [
        success(
          saved.copyWith(reminderLead: ReminderLead.hours2),
          savingLead: true,
        ),
        success(saved.copyWith(reminderLead: ReminderLead.hours2)),
      ],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'goes back when it fails',
      setUp: () =>
          when(() => notifications.saveReminderLead(any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await viewModel.changeReminderLead(ReminderLead.minutes30);
      },
      skip: 3,
      expect: () => [success(saved, saveFailure: const NetworkFailure())],
    );
  });

  group('the permission of the phone', () {
    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'is read again when she comes back to the app',
      setUp: () {
        var answers = [PushPermission.denied, PushPermission.granted];
        when(() => push.permission()).thenAnswer((_) async {
          final answer = answers.first;
          if (answers.length > 1) answers = answers.sublist(1);
          return Success(answer);
        });
      },
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        resumes.add(null);
        await pumpEventQueue();
      },
      skip: 1,
      expect: () => [success(saved, offOnDevice: true), success(saved)],
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      '"Abrir ajustes" opens them once; a failure says so',
      setUp: () => when(() => push.openSystemSettings()).thenAnswer((_) async {
        await Future<void>.delayed(Duration.zero);
        return const Failure(UnexpectedFailure());
      }),
      build: build,
      act: (viewModel) async {
        await viewModel.load();
        await Future.wait([viewModel.openSettings(), viewModel.openSettings()]);
      },
      verify: (viewModel) {
        verify(() => push.openSystemSettings()).called(1);
        expect(
          (viewModel.state as NotificationPreferencesSuccess).settingsFailed,
          isTrue,
        );
      },
    );

    blocTest<NotificationPreferencesViewModel, NotificationPreferencesState>(
      'nothing happens before loading',
      build: build,
      act: (viewModel) async {
        await viewModel.openSettings();
        await viewModel.refreshPermission();
        await viewModel.changeReminderLead(ReminderLead.hours2);
      },
      expect: () => <NotificationPreferencesState>[],
    );
  });

  test('isSaving is false outside the list', () {
    expect(const NotificationPreferencesState.loading().isSaving, isFalse);
  });
}
