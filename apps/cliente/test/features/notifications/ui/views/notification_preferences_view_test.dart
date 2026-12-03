import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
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
  const withBoth = NotificationPreferencesSuccess(
    saved,
    showsPush: true,
    showsEmail: true,
    activeChannels: NotificationChannels(push: true, email: true),
  );

  setUpAll(() {
    registerFallbackValue(PreferenceKey.push);
    registerFallbackValue(ReminderLead.hours24);
  });

  setUp(() {
    viewModel = _MockPreferencesViewModel();
    when(() => viewModel.state).thenReturn(withBoth);
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.toggle(any(), value: any(named: 'value')))
        .thenAnswer((_) async {});
    when(() => viewModel.changeReminderLead(any())).thenAnswer((_) async {});
    when(() => viewModel.openSettings()).thenAnswer((_) async {});
    getIt.registerFactory<NotificationPreferencesViewModel>(() => viewModel);
  });

  tearDown(getIt.reset);

  Future<void> show(WidgetTester tester, NotificationPreferencesState state) {
    when(() => viewModel.state).thenReturn(state);
    return tester.pumpRouted(const NotificationPreferencesView());
  }

  Future<void> tapText(WidgetTester tester, String title) async {
    await tester.ensureVisible(find.text(title));
    await tester.pumpAndSettle();
    await tester.tap(find.text(title));
  }

  HSettingsRow rowOf(WidgetTester tester, String title) =>
      tester.widget<HSettingsRow>(find.widgetWithText(HSettingsRow, title));

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    await show(tester, const NotificationPreferencesState.loading());

    verify(() => viewModel.load()).called(1);
    expect(find.byType(HSkeleton), findsWidgets);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  testWidgets('shows what cannot be turned off, with the padlock', (
    tester,
  ) async {
    await show(tester, withBoth);

    expect(find.text(l10n.preferencesAlwaysOnTitle), findsOneWidget);
    expect(find.text(l10n.preferencesAlwaysOnMessage), findsOneWidget);
    // Spec 008: the notices of the salon are in this group too.
    expect(
      l10n.preferencesAlwaysOnMessage,
      contains('horários marcados ou mudados pelo salão'),
    );
    expect(find.byIcon(HoreliaIcons.locked), findsOneWidget);
    expect(find.text('24 horas antes'), findsOneWidget);
    expect(find.text(l10n.preferencesQuietHours), findsOneWidget);
  });

  testWidgets('only the switches of this slice (Q5, FR-030)', (tester) async {
    await show(tester, withBoth);

    expect(rowOf(tester, l10n.preferencesWaitlistTitle).value, isTrue);
    expect(rowOf(tester, l10n.notificationPrefReviewInvitation).value, isTrue);
    expect(
      find.text(l10n.notificationPrefReviewInvitationMessage),
      findsOneWidget,
    );
    expect(rowOf(tester, l10n.channelPush).value, isTrue);
    expect(rowOf(tester, l10n.emailLabel).value, isTrue);
    expect(find.text(l10n.channelWhatsapp), findsNothing);
    expect(find.text(l10n.preferencesCareTitle), findsNothing);
    expect(find.text('Novidades e ofertas'), findsNothing);
  });

  testWidgets('without push or e-mail on, no channel switch', (tester) async {
    await show(tester, const NotificationPreferencesSuccess(saved));

    expect(find.text(l10n.channelPush), findsNothing);
    expect(find.text(l10n.emailLabel), findsNothing);
    expect(find.text(l10n.preferencesSectionChannels), findsNothing);
    expect(find.text(l10n.preferencesWaitlistTitle), findsOneWidget);
  });

  testWidgets('push alone, or e-mail alone', (tester) async {
    await show(
      tester,
      const NotificationPreferencesSuccess(saved, showsPush: true),
    );
    expect(find.text(l10n.channelPush), findsOneWidget);
    expect(find.text(l10n.emailLabel), findsNothing);

    await show(
      tester,
      const NotificationPreferencesSuccess(saved, showsEmail: true),
    );
    expect(find.text(l10n.channelPush), findsNothing);
    expect(find.text(l10n.emailLabel), findsOneWidget);
  });

  testWidgets('each switch saves its own key', (tester) async {
    await show(tester, withBoth);

    for (final (title, key) in [
      (l10n.preferencesWaitlistTitle, PreferenceKey.waitlist),
      (l10n.channelPush, PreferenceKey.push),
      (l10n.emailLabel, PreferenceKey.email),
      (l10n.notificationPrefReviewInvitation, PreferenceKey.reviewInvitation),
    ]) {
      await tapText(tester, title);
      verify(() => viewModel.toggle(key, value: false)).called(1);
    }
  });

  testWidgets('while a switch saves, it is locked and back does nothing', (
    tester,
  ) async {
    await show(
      tester,
      withBoth.copyWith(
        saving: {PreferenceKey.email, PreferenceKey.reviewInvitation},
      ),
    );

    expect(rowOf(tester, l10n.emailLabel).onChanged, isNull);
    expect(
      rowOf(tester, l10n.notificationPrefReviewInvitation).onChanged,
      isNull,
    );
    expect(rowOf(tester, l10n.channelPush).onChanged, isNotNull);
    final scope = tester.widget<PopScope>(
      find.byWidgetPredicate((widget) => widget is PopScope),
    );
    expect(scope.canPop, isFalse);

    // As on the entry screens, back is gone until the answer.
    expect(find.byIcon(HoreliaIcons.back), findsNothing);
  });

  testWidgets('off on the phone: switch off, notice and "Abrir ajustes"', (
    tester,
  ) async {
    await show(tester, withBoth.copyWith(offOnDevice: true));

    final push = rowOf(tester, l10n.channelPush);
    expect(push.value, isFalse);
    expect(push.onChanged, isNull);
    expect(find.text(l10n.preferencesPushOffDevice), findsOneWidget);

    await tapText(tester, l10n.preferencesOpenSettings);
    verify(() => viewModel.openSettings()).called(1);
  });

  testWidgets('says when the settings could not open', (tester) async {
    await show(
      tester,
      withBoth.copyWith(offOnDevice: true, settingsFailed: true),
    );

    expect(find.text(l10n.preferencesOpenSettingsFailed), findsOneWidget);
  });

  testWidgets('back from the settings shows the new state', (tester) async {
    final states = StreamController<NotificationPreferencesState>();
    addTearDown(states.close);
    whenListen(
      viewModel,
      states.stream,
      initialState: withBoth.copyWith(offOnDevice: true),
    );
    await tester.pumpRouted(const NotificationPreferencesView());
    expect(find.text(l10n.preferencesPushOffDevice), findsOneWidget);

    states.add(withBoth);
    await tester.pumpAndSettle();
    expect(find.text(l10n.preferencesPushOffDevice), findsNothing);
    expect(rowOf(tester, l10n.channelPush).value, isTrue);
  });

  testWidgets('the reminder time opens its sheet and saves the choice', (
    tester,
  ) async {
    await show(tester, withBoth);

    await tester.tap(find.text(l10n.preferencesReminderLeadTitle));
    await tester.pumpAndSettle();
    expect(routeShown('reminder-lead'), findsOneWidget);
    await tester.tap(routeShown('reminder-lead'));
    await tester.pumpAndSettle();

    verify(() => viewModel.changeReminderLead(leadFromSheet)).called(1);
  });

  testWidgets('the reminder time is locked while it saves', (tester) async {
    await show(tester, withBoth.copyWith(savingLead: true));

    expect(rowOf(tester, l10n.preferencesReminderLeadTitle).onPressed, isNull);
  });

  testWidgets('says when a change could not be saved', (tester) async {
    await show(tester, withBoth.copyWith(saveFailure: const NetworkFailure()));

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
    await show(
      tester,
      const NotificationPreferencesState.failure(NetworkFailure()),
    );

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tester.tap(find.text(l10n.tryAgain));
    verify(() => viewModel.load()).called(2);
  });

  testWidgets('a guest is invited to sign in (flow rule 16)', (tester) async {
    await show(
      tester,
      const NotificationPreferencesState.failure(UnauthenticatedFailure()),
    );

    expect(find.text(l10n.signInOrCreate), findsOneWidget);
    await tester.tap(find.text(l10n.signInOrCreate));
    await tester.pumpAndSettle();
    expect(routeShown('sign-in'), findsOneWidget);
  });

  testWidgets('opened by a link alone, back goes to Perfil', (tester) async {
    final router = await tester.pumpRouted(const NotificationPreferencesView());

    await tester.tap(find.byIcon(HoreliaIcons.back));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/profile');
  });

  testWidgets('works with text at 2.0 and a screen reader', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await show(tester, withBoth.copyWith(offOnDevice: true));

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text(l10n.preferencesOpenSettings));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(l10n.preferencesPushOffDevice),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
