import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_channels.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_state.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/views/notification_preferences_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockPreferencesViewModel extends MockCubit<NotificationPreferencesState>
    implements NotificationPreferencesViewModel;

void main() {
  late _MockPreferencesViewModel viewModel;
  const saved = NotificationPreferences();

  setUpAll(() => registerFallbackValue(saved));

  setUp(() {
    viewModel = _MockPreferencesViewModel();
    when(() => viewModel.state)
        .thenReturn(const NotificationPreferencesState.success(saved));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.change(any())).thenAnswer((_) async {});
    getIt.registerFactory<NotificationPreferencesViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Future<void> toggle(WidgetTester tester, String title) async {
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
  }

  bool switchOf(WidgetTester tester, String title) => tester
      .widget<HSettingsRow>(find.widgetWithText(HSettingsRow, title))
      .value!;

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    when(() => viewModel.state)
        .thenReturn(const NotificationPreferencesState.loading());
    await tester.pumpRouted(const NotificationPreferencesView());

    verify(() => viewModel.load()).called(1);
    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  testWidgets('shows what cannot be turned off, with the padlock', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationPreferencesView());

    expect(find.text(l10n.preferencesSectionAppointments), findsOneWidget);
    expect(find.text(l10n.preferencesAlwaysOnTitle), findsOneWidget);
    expect(find.text(l10n.preferencesAlwaysOnMessage), findsOneWidget);
    expect(find.byIcon(HoreliaIcons.locked), findsOneWidget);
    expect(find.text(l10n.preferencesReminderLeadTitle), findsOneWidget);
    expect(find.text('24 horas antes'), findsOneWidget);
  });

  testWidgets('the reminder time opens its sheet and saves the choice', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationPreferencesView());

    await tester.tap(find.text(l10n.preferencesReminderLeadTitle));
    await tester.pumpAndSettle();
    expect(routeShown('reminder-lead'), findsOneWidget);
    await tester.tap(routeShown('reminder-lead'));
    await tester.pumpAndSettle();

    verify(() => viewModel.change(saved.copyWith(reminderLead: leadFromSheet)))
        .called(1);
  });

  testWidgets('the same reminder time saves nothing', (tester) async {
    when(() => viewModel.state).thenReturn(
      const NotificationPreferencesState.success(
        NotificationPreferences(reminderLead: leadFromSheet),
      ),
    );
    await tester.pumpRouted(const NotificationPreferencesView());

    await tester.tap(find.text(l10n.preferencesReminderLeadTitle));
    await tester.pumpAndSettle();
    await tester.tap(routeShown('reminder-lead'));
    await tester.pumpAndSettle();

    verifyNever(() => viewModel.change(any()));
  });

  testWidgets('says the reminder time she chose', (tester) async {
    for (final (lead, text) in [
      (ReminderLead.minutes30, '30 minutos antes'),
      (ReminderLead.hours2, '2 horas antes'),
      (ReminderLead.hours6, '6 horas antes'),
    ]) {
      when(() => viewModel.state).thenReturn(
        NotificationPreferencesState.success(
          NotificationPreferences(reminderLead: lead),
        ),
      );
      await tester.pumpRouted(const NotificationPreferencesView());

      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('news and offers start off; the rest as she left it', (
    tester,
  ) async {
    await tester.pumpRouted(const NotificationPreferencesView());

    expect(switchOf(tester, l10n.preferencesWaitlistTitle), isTrue);
    expect(switchOf(tester, l10n.preferencesCareTitle), isTrue);
    expect(switchOf(tester, l10n.preferencesMarketingTitle), isFalse);
    expect(switchOf(tester, l10n.channelPush), isTrue);
    expect(switchOf(tester, l10n.channelWhatsapp), isTrue);
    expect(switchOf(tester, l10n.emailLabel), isFalse);
    expect(find.text(l10n.preferencesQuietHours), findsOneWidget);
  });

  testWidgets('each switch saves its own change', (tester) async {
    await tester.pumpRouted(const NotificationPreferencesView());

    final changes = {
      l10n.preferencesWaitlistTitle: saved.copyWith(waitlist: false),
      l10n.preferencesCareTitle: saved.copyWith(careReminders: false),
      l10n.preferencesMarketingTitle: saved.copyWith(marketing: true),
      l10n.channelPush: saved.copyWith(push: false),
      l10n.channelWhatsapp: saved.copyWith(whatsapp: false),
      l10n.emailLabel: saved.copyWith(email: true),
    };
    for (final MapEntry(key: title, value: expected) in changes.entries) {
      await toggle(tester, title);
      verify(() => viewModel.change(expected)).called(1);
    }
  });

  testWidgets('says when a change could not be saved', (tester) async {
    when(() => viewModel.state).thenReturn(
      const NotificationPreferencesState.success(
        saved,
        saveFailure: NetworkFailure(),
      ),
    );
    await tester.pumpRouted(const NotificationPreferencesView());

    expect(
      find.text(l10n.preferencesSaveFailedLead, findRichText: true),
      findsNothing,
    );
    expect(find.byType(HAlert), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(HAlert)),
      isSemantics(
        label:
            '${l10n.preferencesSaveFailedLead} '
            '${l10n.preferencesSaveFailedMessage}',
        isLiveRegion: true,
      ),
    );
  });

  testWidgets('offers a retry when it fails to load', (tester) async {
    when(
      () => viewModel.state,
    ).thenReturn(const NotificationPreferencesState.failure(NetworkFailure()));
    await tester.pumpRouted(const NotificationPreferencesView());

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('back goes to Perfil when there is nothing under it', (
    tester,
  ) async {
    final router = await tester.pumpRouted(const NotificationPreferencesView());

    await tester.tap(find.byIcon(HoreliaIcons.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/profile');
  });

  testWidgets('with the real agenda one line says the channels on (P8)', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(
      const NotificationPreferencesState.success(
        saved,
        channels: NotificationChannels(email: true),
      ),
    );
    await tester.pumpRouted(const NotificationPreferencesView());

    final line = l10n.preferencesChannelsOn(
      'pela lista de notificações do app e por e-mail',
    );
    await tester.scrollUntilVisible(find.text(line), 200);
    expect(find.text(line), findsOneWidget);
    expect(find.text(l10n.channelWhatsapp), findsNothing);
    expect(find.text(l10n.channelPush), findsNothing);
  });
}
