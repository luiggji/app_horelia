import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/pump_routed.dart';

void main() {
  var retried = 0;
  var wentOn = 0;
  var secondary = 0;

  setUp(() => retried = wentOn = secondary = 0);

  NotFoundContent gone({bool withAction = true}) => NotFoundContent(
    icon: HoreliaIcons.place,
    title: 'Lugar não encontrado',
    message: 'Ele saiu da Horélia.',
    actionLabel: withAction ? 'Ver lugares' : null,
    onAction: withAction ? () => wentOn++ : null,
  );

  Future<void> show(WidgetTester tester, FailureView view) =>
      tester.pumpApp(Scaffold(body: view));

  testWidgets('offers a retry with the general wording', (tester) async {
    await show(
      tester,
      FailureView(failure: const ServerFailure(), onRetry: () => retried++),
    );

    await tester.tap(find.text(l10n.tryAgain));

    expect(retried, 1);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('says what is gone, in the words of the screen', (tester) async {
    await show(
      tester,
      FailureView(
        failure: const NotFoundFailure(),
        onRetry: () => retried++,
        notFound: gone(),
      ),
    );

    expect(find.text('Lugar não encontrado'), findsOneWidget);
    expect(find.text(l10n.tryAgain), findsNothing);
    await tester.tap(find.text('Ver lugares'));
    expect(wentOn, 1);
    expect(retried, 0);
  });

  testWidgets('what is gone may only offer back', (tester) async {
    await show(
      tester,
      FailureView(
        failure: const NotFoundFailure(),
        onRetry: () => retried++,
        notFound: gone(withAction: false),
      ),
    );

    expect(find.text('Ele saiu da Horélia.'), findsOneWidget);
    expect(find.byType(HButton), findsNothing);
  });

  testWidgets('without its own words, what is gone offers a retry', (
    tester,
  ) async {
    await show(
      tester,
      FailureView(failure: const NotFoundFailure(), onRetry: () => retried++),
    );

    expect(find.text(l10n.tryAgain), findsOneWidget);
  });

  testWidgets('a second way out sits under the retry', (tester) async {
    await show(
      tester,
      FailureView(
        failure: const ServerFailure(),
        onRetry: () => retried++,
        secondaryLabel: l10n.backToHome,
        onSecondary: () => secondary++,
      ),
    );

    await tester.tap(find.text(l10n.backToHome));

    expect(secondary, 1);
  });

  testWidgets('a guest is invited to sign in, whatever the screen says', (
    tester,
  ) async {
    await tester.pumpRouted(
      FailureView(
        failure: const UnauthenticatedFailure(),
        onRetry: () => retried++,
        notFound: gone(),
      ),
    );

    expect(find.text(l10n.signInOrCreate), findsOneWidget);
    expect(find.text('Lugar não encontrado'), findsNothing);
  });

  testWidgets('a screen that centers it already gets only the message', (
    tester,
  ) async {
    await show(
      tester,
      FailureView(
        failure: const ServerFailure(),
        onRetry: () => retried++,
        centered: false,
      ),
    );

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byType(HStateView), findsOneWidget);
  });
}
