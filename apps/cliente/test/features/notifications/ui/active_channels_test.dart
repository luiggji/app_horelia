import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/channels_text.dart';
import 'package:horelia_cliente/features/notifications/ui/widgets/reminder_sheet.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/flow_e_fixtures.dart';
import '../../../helpers/pump_app.dart';

class _Notifications extends Mock implements NotificationsRepository;

class _Appointments extends Mock implements AppointmentsRepository;

/// The channels that are on (spec 005, research R18, P8): CLI-36, CLI-46 and
/// CLI-62 never name a channel that is off.
void main() {
  late _Notifications notifications;

  setUp(() {
    notifications = _Notifications();
    when(() => notifications.preferences())
        .thenAnswer((_) async => const Success(NotificationPreferences()));
  });

  group('channelsPhrase', () {
    test('the list of the app alone', () {
      expect(
        channelsPhrase(l10n, const NotificationChannels()),
        'pela lista de notificações do app',
      );
    });

    test('with e-mail', () {
      expect(
        channelsPhrase(l10n, const NotificationChannels(email: true)),
        'pela lista de notificações do app e por e-mail',
      );
    });

    test('the words of the V2 screens, with push and WhatsApp', () {
      expect(
        l10n.waitlistChannelsOn(
          channelsPhrase(
            l10n,
            const NotificationChannels(push: true, whatsapp: true),
          ),
        ),
        l10n.waitlistChannels,
      );
      expect(
        l10n.reminderChannelsOn(
          channelsPhrase(
            l10n,
            const NotificationChannels(push: true, whatsapp: true),
          ),
        ),
        l10n.reminderChannels,
      );
    });

    test('the notification of the app and e-mail (spec 006)', () {
      expect(
        channelsPhrase(
          l10n,
          const NotificationChannels(push: true, email: true),
        ),
        'pela notificação do app e por e-mail',
      );
      expect(
        channelsPhrase(l10n, const NotificationChannels(push: true)),
        'pela notificação do app',
      );
    });

    test('every channel on', () {
      expect(
        channelsPhrase(
          l10n,
          const NotificationChannels(email: true, whatsapp: true, push: true),
        ),
        'pela notificação do app, por e-mail e pelo WhatsApp',
      );
    });
  });

  group('the reminder (CLI-46)', () {
    late _Appointments appointments;

    setUp(() => appointments = _Appointments());

    blocTest<ReminderViewModel, ReminderState>(
      'asks the channels once the choices are on screen',
      setUp: () => when(() => notifications.activeChannels()).thenAnswer(
        (_) async => const Success(NotificationChannels(email: true)),
      ),
      build: () => ReminderViewModel(
        appointments,
        friday.id,
        appointment: friday,
        activeChannels: notifications.activeChannels,
      ),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        ReminderState.success(appointment: friday, lead: friday.reminder),
        ReminderState.success(
          appointment: friday,
          lead: friday.reminder,
          channels: const NotificationChannels(email: true),
        ),
      ],
    );

    blocTest<ReminderViewModel, ReminderState>(
      'channels that do not load are only the list of the app',
      setUp: () =>
          when(() => notifications.activeChannels())
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => ReminderViewModel(
        appointments,
        friday.id,
        appointment: friday,
        activeChannels: notifications.activeChannels,
      ),
      act: (viewModel) => viewModel.load(),
      verify: (viewModel) => expect(
        (viewModel.state as ReminderSuccess).channels,
        const NotificationChannels(),
      ),
    );

    blocTest<ReminderViewModel, ReminderState>(
      'without the channels nothing is asked',
      build: () =>
          ReminderViewModel(appointments, friday.id, appointment: friday),
      act: (viewModel) => viewModel.load(),
      expect: () => [
        ReminderState.success(appointment: friday, lead: friday.reminder),
      ],
      verify: (_) => verifyNever(() => notifications.activeChannels()),
    );

    testWidgets('the sheet says the channels that are on', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: ReminderSheet(
            message: 'Vale para o horário de sexta.',
            lead: ReminderLead.hours24,
            onChanged: (_) {},
            onSave: () {},
            channels: const NotificationChannels(),
          ),
        ),
      );

      expect(
        find.text(l10n.reminderChannelsOn('pela lista de notificações do app')),
        findsOneWidget,
      );
      expect(find.text(l10n.reminderChannels), findsNothing);
    });
  });

  setUpAll(() => registerFallbackValue(const NotificationPreferences()));
}
