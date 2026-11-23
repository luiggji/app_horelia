import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/notifications/ui/views/reminder_lead_view.dart';
import 'package:horelia_cliente/features/notifications/ui/widgets/reminder_sheet.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  /// A screen with a button that opens the sheet and keeps what it answers.
  Future<List<ReminderLead?>> open(
    WidgetTester tester, {
    ReminderLead initial = ReminderLead.hours24,
  }) async {
    final answers = <ReminderLead?>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async =>
                  answers.add(await context.push<ReminderLead>('/sheet')),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/sheet',
          builder: (_, _) => Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ReminderLeadView(initial: initial),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp.router(
          theme: HoreliaTheme.light(),
          routerConfig: router,
          locale: const Locale('pt', 'BR'),
          supportedLocales: const [Locale('pt', 'BR')],
          localizationsDelegates: appLocalizationsDelegates,
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return answers;
  }

  testWidgets('offers the four times, the longest first, for the next ones', (
    tester,
  ) async {
    await open(tester, initial: ReminderLead.hours6);

    expect(find.text(l10n.reminderTitle), findsOneWidget);
    expect(find.text(l10n.reminderForNext), findsOneWidget);
    final tops = [
      for (final lead in ReminderSheet.choices)
        tester.getTopLeft(find.text(l10n.reminderLead(lead.name))).dy,
    ];
    expect(tops, [...tops]..sort());
    expect(ReminderSheet.choices.first, ReminderLead.hours24);
    expect(
      tester.getSemantics(find.text(l10n.reminderLead('hours6'))),
      isSemantics(label: l10n.reminderLead('hours6'), isChecked: true),
    );
  });

  testWidgets('closes with the choice when she saves', (tester) async {
    final answers = await open(tester);

    await tester.tap(find.text(l10n.reminderLead('minutes30')));
    await tester.pump();
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(answers, [ReminderLead.minutes30]);
    expect(find.text(l10n.reminderTitle), findsNothing);
  });

  testWidgets('saving without touching keeps the choice she had', (
    tester,
  ) async {
    final answers = await open(tester, initial: ReminderLead.hours2);

    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();

    expect(answers, [ReminderLead.hours2]);
  });
}
