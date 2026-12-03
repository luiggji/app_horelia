import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';
import 'package:horelia_negocios/features/booking_rules/domain/repositories/booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/ui/booking_rules_texts.dart';
import 'package:horelia_negocios/features/booking_rules/ui/views/booking_rules_page.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/test_app.dart';
import '../../booking_rules_fixtures.dart';

class _MockRepository extends Mock implements BookingRulesRepository;

const _rules = '/e/${DemoIds.belaFlor}/rules';

Future<GoRouter> _open(
  WidgetTester tester, {
  String location = _rules,
  Size size = wideScreen,
  double textScale = 1,
}) async {
  useScreen(tester, size);
  await getIt<SessionListenable>().start();
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

Future<_MockRepository> _mock() async {
  final repository = _MockRepository();
  await getIt.unregister<BookingRulesRepository>();
  getIt.registerSingleton<BookingRulesRepository>(repository);
  return repository;
}

Finder _input(BookingRule rule) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is HTextField && widget.label == l10n.ruleTitle(rule),
  ),
  matching: find.byType(TextField),
);

Future<void> _type(WidgetTester tester, BookingRule rule, String text) async {
  await tester.enterText(_input(rule), text);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.text(l10n.rulesSave));
  await tester.settle();
}

Future<BookingRuleValues> _saved() async =>
    (await getIt<BookingRulesRepository>().load(DemoIds.belaFlor))
        .valueOrNull!
        .values;

void main() {
  setUpAll(() => registerFallbackValue(defaultRules));

  setUp(() => setUpApp(salonSettings: true));

  testWidgets('the seven rules, what each does, and the defaults', (
    tester,
  ) async {
    await _open(tester);
    expect(find.byType(SalonShell), findsOneWidget);
    expect(find.text(l10n.rulesTitle), findsOneWidget);
    for (final rule in BookingRule.numeric) {
      expect(_input(rule), findsOneWidget);
    }
    expect(find.text(l10n.rulesNoPreferenceTitle), findsOneWidget);
    expect(find.text(l10n.rulesMinAdvanceSentence('2 horas')), findsOneWidget);
    expect(find.text(l10n.rulesHorizonSentence('60 dias')), findsOneWidget);
    expect(
      find.text(l10n.rulesSlotStepSentence(30, '09:00', '09:30')),
      findsOneWidget,
    );
    expect(find.text(l10n.rulesFreeCancelSentence('24 horas')), findsOneWidget);
    expect(
      find.text(l10n.rulesLateToleranceSentence('15 minutos')),
      findsOneWidget,
    );
    expect(find.text(l10n.rulesMaxFutureSentence(3)), findsOneWidget);
    expect(find.text(l10n.rulesNoPreferenceOn), findsOneWidget);
    expect(find.text(l10n.rulesDefault('30 min')), findsNWidgets(2));
    // Only the advance is not at the default.
    expect(find.text(l10n.rulesResetDefault), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        l10n.rulesResetDefaultSemantic(l10n.rulesMinAdvanceTitle),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.rulesNewOnly), findsOneWidget);
    expect(find.text(l10n.rulesUnsaved), findsNothing);
  });

  testWidgets('a new deadline: before and after, "Vale para os novos", '
      'then saved', (tester) async {
    await _open(tester);
    await _type(tester, BookingRule.freeCancel, '48');
    expect(find.text(l10n.rulesFreeCancelSentence('48 horas')), findsOneWidget);
    await _save(tester);
    expect(find.text(l10n.rulesConfirmTitle), findsOneWidget);
    expect(
      find.text(
        l10n.rulesConfirmChange(
          l10n.rulesFreeCancelTitle,
          '24 horas',
          '48 horas',
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(l10n.rulesNewOnly), findsNWidgets(2));
    await tester.tap(find.text(l10n.rulesConfirmSave));
    await tester.settle();
    expect(find.text(l10n.rulesSavedToast), findsOneWidget);
    expect((await _saved()).freeCancelHours, 48);
    expect(find.text(l10n.rulesDiscard), findsNothing);
  });

  testWidgets('"Voltar" on the confirmation sends nothing', (tester) async {
    await _open(tester);
    await _type(tester, BookingRule.lateTolerance, '0');
    expect(find.text(l10n.rulesLateToleranceNone), findsOneWidget);
    await _save(tester);
    await tester.tap(find.text(l10n.rulesConfirmBack));
    await tester.settle();
    expect(find.text(l10n.rulesConfirmTitle), findsNothing);
    expect((await _saved()).lateToleranceMinutes, 15);
    expect(find.text(l10n.rulesDiscard), findsOneWidget);
  });

  testWidgets('out of the limits: the limit is written and nothing opens', (
    tester,
  ) async {
    await _open(tester);
    await _type(tester, BookingRule.horizon, '400');
    await _type(tester, BookingRule.slotStep, '');
    await _save(tester);
    expect(find.text(l10n.rulesConfirmTitle), findsNothing);
    expect(find.text('De 1 a 365 dias'), findsOneWidget);
    expect(find.text('De 5 a 120 minutos'), findsOneWidget);
    expect((await _saved()).horizonDays, 60);
    // Fixing the value clears its error.
    await _type(tester, BookingRule.horizon, '90');
    expect(find.text('De 1 a 365 dias'), findsNothing);
  });

  testWidgets('"Voltar ao padrão" and "Descartar mudanças" write the value '
      'back', (tester) async {
    await _open(tester);
    await tester.tap(find.text(l10n.rulesResetDefault));
    await tester.settle();
    expect(find.text(l10n.rulesMinAdvanceSentence('30 minutos')), findsOne);
    expect(
      tester.widget<TextField>(_input(BookingRule.minAdvance)).controller?.text,
      '30',
    );
    await tester.tap(find.text(l10n.rulesDiscard));
    await tester.settle();
    expect(
      tester.widget<TextField>(_input(BookingRule.minAdvance)).controller?.text,
      '120',
    );
    expect(find.text(l10n.rulesUnsaved), findsNothing);
  });

  testWidgets('"Sem preferência" turned off, and back to the default', (
    tester,
  ) async {
    await _open(tester);
    await tester.tap(find.text(l10n.rulesSwitchOn));
    await tester.settle();
    expect(find.text(l10n.rulesNoPreferenceOff), findsOneWidget);
    expect(find.text(l10n.rulesSwitchOff), findsOneWidget);
    expect(find.text(l10n.rulesResetDefault), findsNWidgets(2));
    final reset = find.text(l10n.rulesResetDefault).last;
    await Scrollable.ensureVisible(tester.element(reset), alignment: 0.5);
    await tester.pump();
    await tester.tap(reset);
    await tester.settle();
    expect(find.text(l10n.rulesNoPreferenceOn), findsOneWidget);
  });

  testWidgets('only to consult: values written, nothing to change', (
    tester,
  ) async {
    await _open(tester, location: '/e/${DemoIds.dalia}/rules');
    expect(find.byType(ReadOnlyBadge), findsWidgets);
    expect(find.text(l10n.rulesReadOnlyHint), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('48 horas'), findsOneWidget);
    expect(find.text(l10n.rulesSave), findsNothing);
    expect(find.text(l10n.rulesResetDefault), findsNothing);
  });

  testWidgets('a salon not hers: "não encontrada" with a way out', (
    tester,
  ) async {
    final router = await _open(
      tester,
      location: '/e/7b1e0c62-4f0a-4c39-9a51-0000000000ff/rules',
    );
    expect(find.text(l10n.notFoundTitle), findsOneWidget);
    await tester.tap(find.text(l10n.notFoundAction));
    await tester.settle();
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      EstablishmentsRoute.path,
    );
  });

  testWidgets('loading, then offline with "Tentar de novo"', (tester) async {
    final repository = await _mock();
    final answer = Completer<Result<BookingRules>>();
    when(() => repository.load(any())).thenAnswer((_) => answer.future);
    await _open(tester);
    expect(find.byType(RulesSkeleton), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.rulesLoading), findsOneWidget);
    answer.complete(const Failure(NetworkFailure()));
    await tester.settle();
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.notFoundTitle), findsNothing);
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(bookingRules()));
    await tester.tap(find.text(l10n.previewRetry));
    await tester.settle();
    expect(find.text(l10n.rulesTitle), findsOneWidget);
  });

  testWidgets('an error that is not offline', (tester) async {
    final repository = await _mock();
    when(() => repository.load(any()))
        .thenAnswer((_) async => const Failure(ServerFailure()));
    await _open(tester);
    expect(find.text(l10n.errorGenericTitle), findsOneWidget);
  });

  testWidgets('saving locks the form; a refusal says why and keeps it', (
    tester,
  ) async {
    final repository = await _mock();
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(bookingRules()));
    final answer = Completer<Result<BookingRuleValues>>();
    when(() => repository.save(any(), any(), any()))
        .thenAnswer((_) => answer.future);
    await _open(tester);
    await _type(tester, BookingRule.maxFutureBookings, '5');
    await _save(tester);
    await tester.tap(find.text(l10n.rulesConfirmSave));
    await tester.pump();
    expect(find.text(l10n.rulesSaving), findsOneWidget);
    expect(
      tester.widget<TextField>(_input(BookingRule.horizon)).enabled,
      isFalse,
    );
    answer.complete(
      const Failure(ConflictFailure(code: ConflictCodes.invalidBookingRule)),
    );
    await tester.settle();
    expect(find.text(l10n.rulesInvalidRefusal), findsOneWidget);
    expect(
      tester
          .widget<TextField>(_input(BookingRule.maxFutureBookings))
          .controller
          ?.text,
      '5',
    );
  });

  testWidgets('a refusal of the salon closed', (tester) async {
    final repository = await _mock();
    when(() => repository.load(any()))
        .thenAnswer((_) async => Success(bookingRules()));
    when(() => repository.save(any(), any(), any())).thenAnswer(
      (_) async => const Failure(
        ConflictFailure(code: ConflictCodes.establishmentClosed),
      ),
    );
    await _open(tester);
    await _type(tester, BookingRule.horizon, '90');
    await _save(tester);
    await tester.tap(find.text(l10n.rulesConfirmSave));
    await tester.settle();
    expect(find.text(l10n.refusalEstablishmentClosed), findsOneWidget);
  });

  testWidgets('phone: the short notice at the bottom', (tester) async {
    await _open(tester, size: phoneScreen);
    expect(find.text(l10n.rulesNewOnlyShort), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('640 px and font 2.0 keep everything readable', (tester) async {
    await _open(tester, size: const Size(640, 900), textScale: 2);
    expect(find.text(l10n.rulesTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the guard asks before leaving with changes', (tester) async {
    final router = await _open(tester);
    await _type(tester, BookingRule.horizon, '90');
    router.go('/e/${DemoIds.belaFlor}/services');
    await tester.settle();
    expect(find.text(l10n.unsavedChanges), findsOneWidget);
    await tester.tap(find.text(l10n.unsavedChangesStay));
    await tester.settle();
    expect(router.routerDelegate.currentConfiguration.uri.path, _rules);
  });

  group('texts', () {
    test('durations and short values', () {
      expect(l10n.ruleDuration(45), '45 minutos');
      expect(l10n.ruleDuration(60), '1 hora');
      expect(l10n.ruleDuration(90), '1 hora e 30 minutos');
      final values = defaultRules
          .withNumber(BookingRule.minAdvance, 90)
          .withNoPreference(enabled: false);
      expect(
        l10n.ruleValue(BookingRule.minAdvance, values),
        '1 hora e 30 minutos',
      );
      expect(
        l10n.ruleValue(
          BookingRule.minAdvance,
          defaultRules.withNumber(BookingRule.minAdvance, 0),
        ),
        '0 min',
      );
      expect(l10n.ruleValue(BookingRule.noPreference, values), 'Desligado');
      expect(l10n.ruleValue(BookingRule.slotStep, values), '30 min');
      expect(l10n.ruleValue(BookingRule.lateTolerance, values), '15 min');
    });

    test('a rule at zero says so', () {
      final zero = defaultRules
          .withNumber(BookingRule.minAdvance, 0)
          .withNumber(BookingRule.freeCancel, 0);
      expect(
        l10n.ruleSentence(BookingRule.minAdvance, zero),
        l10n.rulesMinAdvanceNone,
      );
      expect(
        l10n.ruleSentence(BookingRule.freeCancel, zero),
        l10n.rulesFreeCancelNone,
      );
    });

    test('units and limits', () {
      expect(l10n.ruleUnit(BookingRule.maxFutureBookings), 'horários');
      expect(l10n.ruleUnit(BookingRule.noPreference), 'horários');
      expect(
        l10n.ruleRange(BookingRule.freeCancel, const RuleRange(0, 168)),
        'De 0 a 168 horas',
      );
      expect(
        l10n.ruleRange(BookingRule.maxFutureBookings, const RuleRange(1, 20)),
        'De 1 a 20 horários',
      );
      expect(l10n.ruleRange(BookingRule.horizon, null), l10n.rulesNotNumber);
    });
  });
}
