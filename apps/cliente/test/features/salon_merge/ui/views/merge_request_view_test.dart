import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_state.dart';
import 'package:horelia_cliente/features/salon_merge/ui/view_models/merge_request_view_model.dart';
import 'package:horelia_cliente/features/salon_merge/ui/views/merge_request_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<MergeRequestState>
    implements MergeRequestViewModel;

final MergeRequest request = MergeRequest(
  id: 'r1',
  status: MergeRequestStatus.pending,
  establishmentId: 'e1',
  establishmentName: 'Studio Bela Flor',
  initials: 'SF',
  accentColor: 0xFFB63B64,
  completedCount: 6,
  upcomingCount: 1,
  // 02:30 UTC on the 10th is still the 9th in Brasília.
  expiresAt: ZonedDateTime.fromUtc(
    DateTime.utc(2026, 12, 10, 2, 30),
    EstablishmentTimeZone.saoPaulo,
  ),
);

void main() {
  late _MockViewModel viewModel;

  void show(MergeRequestState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    viewModel = _MockViewModel();
    show(MergeRequestState.pending(request: request));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.accept()).thenAnswer((_) async {});
    when(() => viewModel.decline()).thenAnswer((_) async {});
    getIt.registerFactoryParam<MergeRequestViewModel, String, void>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  Widget scaled(Widget child, double scale) => Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child,
    ),
  );

  Future<void> open(
    WidgetTester tester, {
    bool asSheet = false,
    double scale = 1,
  }) async {
    await tester.pumpRouted(
      scaled(MergeRequestView(requestId: 'r1', asSheet: asSheet), scale),
    );
    await tester.pump();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('loads on opening and shows the skeleton meanwhile', (
    tester,
  ) async {
    show(const MergeRequestState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  group('the request', () {
    for (final asSheet in [false, true]) {
      testWidgets('shows the salon, the numbers and the deadline in its zone '
          '(${asSheet ? 'sheet' : 'screen'})', (tester) async {
        await open(tester, asSheet: asSheet);

        expect(find.text(l10n.mergeRequestTitle), findsOneWidget);
        expect(
          find.text(l10n.mergeRequestBody('Studio Bela Flor')),
          findsOneWidget,
        );
        expect(
          find.text(
            l10n.mergeRequestCounts('6 atendimentos e 1 horário marcado'),
          ),
          findsOneWidget,
        );
        expect(
          find.text(l10n.mergeRequestAfterAppointments(1)),
          findsOneWidget,
        );
        expect(find.text(l10n.mergeRequestAfterNote), findsOneWidget);
        expect(find.text(l10n.mergeRequestAfterDecline), findsOneWidget);
        expect(
          find.text(l10n.mergeRequestDeadline('9 de dezembro')),
          findsOneWidget,
        );
        expect(
          find.byType(HBottomSheet),
          asSheet ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('the salon with its logo, its name and where it is', (
      tester,
    ) async {
      show(
        MergeRequestState.pending(
          request: request.copyWith(
            logoRef: 'assets/demo/nicho-cabelo.jpg',
            addressLine: 'Centro · Santo Antônio da Platina',
          ),
        ),
      );
      await open(tester);

      final logo = tester.widget<HSalonLogo>(find.byType(HSalonLogo));
      expect(logo.image, isA<AssetImage>());
      expect(find.text('SF'), findsNothing);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.text('Centro · Santo Antônio da Platina'), findsOneWidget);
      expect(
        find.bySemanticsLabel(l10n.mergeRequestSalonLogo('Studio Bela Flor')),
        findsOneWidget,
      );
    });

    testWidgets('the street of the board and the ring in the color of the '
        'salon, around its initials', (tester) async {
      show(
        MergeRequestState.pending(
          request: request.copyWith(
            initials: 'BF',
            accentColor: 0xFF2F6B4F,
            addressLine: 'Rua das Acácias, 120 · Centro',
          ),
        ),
      );
      await open(tester);

      final logo = tester.widget<HSalonLogo>(find.byType(HSalonLogo));
      expect(logo.accent, const Color(0xFF2F6B4F));
      expect(logo.initials, 'BF');
      expect(find.text('BF'), findsOneWidget);
      expect(find.text('Rua das Acácias, 120 · Centro'), findsOneWidget);
    });

    testWidgets('without a logo, the letters of the salon; without an '
        'address, only the name', (tester) async {
      await open(tester);

      final logo = tester.widget<HSalonLogo>(find.byType(HSalonLogo));
      expect(logo.image, isNull);
      expect(find.text('SF'), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      expect(find.textContaining(' · '), findsNothing);
      expect(
        find.bySemanticsLabel(l10n.mergeRequestSalonLogo('Studio Bela Flor')),
        findsOneWidget,
      );
    });

    testWidgets('a number that is 0 is left out', (tester) async {
      show(
        MergeRequestState.pending(request: request.copyWith(upcomingCount: 0)),
      );
      await open(tester);

      expect(
        find.text(l10n.mergeRequestCounts('6 atendimentos')),
        findsOneWidget,
      );
      expect(find.text(l10n.mergeRequestAfterAppointments(0)), findsOneWidget);
    });

    testWidgets('"Aceitar" and "Agora não" answer', (tester) async {
      await open(tester);

      await tapText(tester, l10n.mergeRequestAccept);
      await tapText(tester, l10n.mergeRequestDecline);

      verify(() => viewModel.accept()).called(1);
      verify(() => viewModel.decline()).called(1);
    });

    testWidgets('fits with the text at 200% and reads well aloud', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, scale: 2);

      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(l10n.mergeRequestTitle), findsOneWidget);
      await tester.ensureVisible(find.text(l10n.mergeRequestDecline));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(l10n.mergeRequestDeadline('9 de dezembro')),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      semantics.dispose();
    });

    testWidgets('as a sheet it fits with the text at 200% too', (tester) async {
      await open(tester, asSheet: true, scale: 2);

      expect(tester.takeException(), isNull);
      expect(find.text(l10n.mergeRequestAccept), findsOneWidget);
    });
  });

  group('sending', () {
    testWidgets('locks both buttons and the way back (rule 13)', (
      tester,
    ) async {
      show(
        MergeRequestState.pending(
          request: request,
          sending: true,
          lastChoice: true,
        ),
      );
      await open(tester);

      final accept = tester.widget<HButton>(
        find.widgetWithText(HButton, l10n.mergeRequestAccepting),
      );
      expect(accept.loading, isTrue);
      expect(accept.onPressed, isNull);
      expect(
        tester
            .widget<HButton>(
              find.widgetWithText(HButton, l10n.mergeRequestDecline),
            )
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<PopScope>(
              find.byWidgetPredicate((widget) => widget is PopScope),
            )
            .canPop,
        isFalse,
      );
    });

    testWidgets('"Agora não" shows its own ring', (tester) async {
      show(
        MergeRequestState.pending(
          request: request,
          sending: false,
          lastChoice: false,
        ),
      );
      await open(tester, asSheet: true);

      expect(
        tester
            .widget<HButton>(
              find.widgetWithText(HButton, l10n.mergeRequestDeclining),
            )
            .loading,
        isTrue,
      );
    });

    testWidgets('a failure says so and keeps the request to answer again', (
      tester,
    ) async {
      show(
        MergeRequestState.pending(
          request: request,
          failure: const ServerFailure(),
          lastChoice: true,
        ),
      );
      await open(tester);

      expect(find.textContaining(l10n.mergeRequestFailedLead), findsOneWidget);
      expect(find.text(l10n.mergeRequestAccept), findsOneWidget);
      await tapText(tester, l10n.mergeRequestAccept);
      verify(() => viewModel.accept()).called(1);
    });
  });

  group('answered', () {
    testWidgets('accepted here: done, with Agendamentos or close', (
      tester,
    ) async {
      show(
        MergeRequestState.accepted(
          request: request.copyWith(status: MergeRequestStatus.accepted),
          justNow: true,
        ),
      );
      final router = await tester.pumpRouted(
        const MergeRequestView(requestId: 'r1'),
      );
      await tester.pump();

      expect(find.text(l10n.mergeRequestAcceptedTitle), findsOneWidget);
      expect(
        find.text(l10n.mergeRequestAccepted('Studio Bela Flor', 1)),
        findsOneWidget,
      );
      await tapText(tester, l10n.mergeRequestSeeAppointments);
      expect(router.uri.path, '/appointments');
    });

    testWidgets('accepted before, here or on another phone', (tester) async {
      show(
        MergeRequestState.accepted(
          request: request.copyWith(status: MergeRequestStatus.accepted),
        ),
      );
      await open(tester);

      expect(find.text(l10n.mergeRequestAnsweredTitle), findsOneWidget);
      expect(
        find.text(l10n.mergeRequestAnsweredAccepted('Studio Bela Flor')),
        findsOneWidget,
      );
    });

    testWidgets('accepted before, with the day of the answer in the zone '
        'of the salon', (tester) async {
      show(
        MergeRequestState.accepted(
          request: request.copyWith(
            status: MergeRequestStatus.accepted,
            // 01:00 UTC on the 5th is still the 4th in Brasília.
            answeredAt: ZonedDateTime.fromUtc(
              DateTime.utc(2026, 12, 5, 1),
              EstablishmentTimeZone.saoPaulo,
            ),
          ),
        ),
      );
      await open(tester);

      expect(
        find.text(
          l10n.mergeRequestAnsweredAcceptedOn(
            '4 de dezembro',
            'Studio Bela Flor',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.text(l10n.mergeRequestAnsweredAccepted('Studio Bela Flor')),
        findsNothing,
      );
    });

    testWidgets('declined before, with the day of the answer', (tester) async {
      show(
        MergeRequestState.declined(
          request: request.copyWith(
            status: MergeRequestStatus.declined,
            answeredAt: ZonedDateTime.fromUtc(
              DateTime.utc(2026, 12, 4, 15),
              EstablishmentTimeZone.saoPaulo,
            ),
          ),
        ),
      );
      await open(tester);

      expect(
        find.text(l10n.mergeRequestAnsweredDeclinedOn('4 de dezembro')),
        findsOneWidget,
      );
      expect(find.text(l10n.mergeRequestAnsweredDeclined), findsNothing);
    });

    testWidgets('declined before leads to the notifications', (tester) async {
      show(
        MergeRequestState.declined(
          request: request.copyWith(status: MergeRequestStatus.declined),
        ),
      );
      final router = await tester.pumpRouted(
        const MergeRequestView(requestId: 'r1'),
      );
      await tester.pump();

      expect(find.text(l10n.mergeRequestAnsweredDeclined), findsOneWidget);
      await tapText(tester, l10n.mergeRequestSeeNotifications);
      expect(router.uri.path, '/notifications');
    });

    testWidgets('declined here: a short notice, and it closes', (tester) async {
      whenListen(
        viewModel,
        Stream.value(
          MergeRequestState.declined(
            request: request.copyWith(status: MergeRequestStatus.declined),
            justNow: true,
          ),
        ),
        initialState: MergeRequestState.pending(request: request),
      );
      final router = await tester.pumpRouted(
        const MergeRequestView(requestId: 'r1'),
      );
      await tester.pump();

      expect(find.text(l10n.mergeRequestDeclined), findsOneWidget);
      await tester.pumpAndSettle();
      expect(router.uri.path, '/home');
    });
  });

  group('nothing to answer', () {
    for (final (reason, title, message) in [
      (
        MergeRequestClosedReason.expired,
        l10n.mergeRequestExpiredTitle,
        l10n.mergeRequestExpired,
      ),
      (
        MergeRequestClosedReason.notFound,
        l10n.mergeRequestNotFoundTitle,
        l10n.mergeRequestNotFound,
      ),
      (
        MergeRequestClosedReason.noLongerValid,
        l10n.mergeRequestNoLongerValidTitle,
        l10n.mergeRequestNoLongerValid,
      ),
    ]) {
      testWidgets('${reason.name} says why and leads to the notifications', (
        tester,
      ) async {
        show(MergeRequestState.closed(reason: reason));
        final router = await tester.pumpRouted(
          const MergeRequestView(requestId: 'r1'),
        );
        await tester.pump();

        expect(find.text(title), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(find.text(l10n.mergeRequestAccept), findsNothing);
        await tapText(tester, l10n.mergeRequestSeeNotifications);
        expect(router.uri.path, '/notifications');
      });
    }

    testWidgets('a guest is invited to sign in', (tester) async {
      show(const MergeRequestState.guest());
      await open(tester);

      expect(find.text(l10n.mergeRequestGuestTitle), findsOneWidget);
      await tapText(tester, l10n.signInOrCreate);
      expect(routeShown('sign-in'), findsOneWidget);
    });

    testWidgets('without internet it offers to try again', (tester) async {
      show(const MergeRequestState.failure(NetworkFailure()));
      await open(tester);

      expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
      await tapText(tester, l10n.tryAgain);
      verify(() => viewModel.load()).called(2);
    });
  });
}
