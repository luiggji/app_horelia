import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/permissions/ui/views/permission_view.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockPermissionViewModel extends MockCubit<PermissionState>
    implements PermissionViewModel;

void main() {
  late _MockPermissionViewModel viewModel;
  PermissionKind? asked;
  OfferMoment? askedMoment;

  setUp(() {
    viewModel = _MockPermissionViewModel();
    when(() => viewModel.state).thenReturn(const PermissionState.initial());
    when(() => viewModel.allow()).thenAnswer((_) async {});
    when(() => viewModel.check(entryHasCaller: any(named: 'entryHasCaller')))
        .thenAnswer((_) async {});
    getIt.registerFactoryParam<
      PermissionViewModel,
      PermissionKind,
      OfferMoment?
    >((kind, moment) {
      asked = kind;
      askedMoment = moment;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  testWidgets('explains the location and asks for it', (tester) async {
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.location),
    );

    expect(asked, PermissionKind.location);
    expect(find.text(l10n.locationTitle), findsOneWidget);
    expect(find.byType(HLocationIllustration), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.permissionStep(1, 2)), findsOneWidget);

    await tester.tap(find.text(l10n.locationAllow));
    verify(() => viewModel.allow()).called(1);
  });

  testWidgets('explains the notifications, and "agora não" skips', (
    tester,
  ) async {
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    expect(find.text(l10n.notificationsTitle), findsOneWidget);
    expect(find.byType(HNotificationsIllustration), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.permissionStep(2, 2)), findsOneWidget);

    await tester.tap(find.text(l10n.notNow));
    verify(() => viewModel.skip()).called(1);
  });

  testWidgets('waits for the phone with the button turning', (tester) async {
    when(() => viewModel.state).thenReturn(const PermissionState.loading());
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.location),
    );

    final allow = tester.widget<HButton>(
      find.widgetWithText(HButton, l10n.locationAllow),
    );
    expect(allow.loading, isTrue);
    expect(
      tester
          .widget<HButton>(find.widgetWithText(HButton, l10n.notNow))
          .onPressed,
      isNull,
    );
  });

  for (final (kind, next) in [
    (PermissionKind.location, '/permissions/notifications'),
    (PermissionKind.notifications, '/home'),
  ]) {
    testWidgets('after ${kind.name}, goes to $next', (tester) async {
      whenListen(
        viewModel,
        Stream.value(const PermissionState.success()),
        initialState: const PermissionState.initial(),
      );
      final router = await tester.pumpRouted(PermissionView(kind: kind));
      await tester.pumpAndSettle();

      expect(router.uri.path, next);
    });
  }

  testWidgets('asks whether to offer, alone in the entry flow', (tester) async {
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    verify(() => viewModel.check()).called(1);
    expect(askedMoment, OfferMoment.signUp);
  });

  testWidgets('while it finds out, only the background shows', (tester) async {
    when(() => viewModel.state).thenReturn(const PermissionState.checking());
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    expect(find.text(l10n.notificationsTitle), findsNothing);
    expect(find.text(l10n.notificationsAllow), findsNothing);
  });

  testWidgets('right after signing in, no steps (P1)', (tester) async {
    await tester.pumpRouted(
      const PermissionView(
        kind: PermissionKind.notifications,
        moment: OfferMoment.signIn,
      ),
    );

    expect(askedMoment, OfferMoment.signIn);
    expect(find.text(l10n.notificationsTitle), findsOneWidget);
    expect(find.byType(HStepDots), findsNothing);
  });

  testWidgets('while the phone asks, the screen stays (FR-017)', (
    tester,
  ) async {
    when(() => viewModel.state).thenReturn(const PermissionState.loading());
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    final scope = tester.widget<PopScope>(
      find.byWidgetPredicate((widget) => widget is PopScope),
    );
    expect(scope.canPop, isFalse);
    await tester.tap(find.text(l10n.notificationsAllow), warnIfMissed: false);
    verifyNever(() => viewModel.allow());
  });

  testWidgets('works with text at 2.0 and a screen reader', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final semantics = tester.ensureSemantics();
    await tester.pumpRouted(
      const PermissionView(kind: PermissionKind.notifications),
    );

    expect(tester.takeException(), isNull);
    expect(
      find.bySemanticsLabel(l10n.notificationsIllustration),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
