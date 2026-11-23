import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<ReviewState> implements ReviewViewModel;

void main() {
  late _MockViewModel viewModel;

  void show(ReviewState state) => when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(ReviewPraise.service);
    viewModel = _MockViewModel();
    show(ReviewState.success(appointment: done));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.submit(text: any(named: 'text')))
        .thenAnswer((_) async {});
    getIt.registerFactoryParam<ReviewViewModel, String, Appointment?>(
      (_, _) => viewModel,
    );
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) =>
      tester.pumpRouted(ReviewView(id: done.id, appointment: done));

  /// The screen over another one, as the appointment opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  HButton sendButton(WidgetTester tester) =>
      tester.widget<HButton>(find.widgetWithText(HButton, l10n.reviewSend));

  testWidgets('shows the skeleton while the appointment loads', (tester) async {
    show(const ReviewState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    expect(find.byType(HLoadingView), findsNothing);
    expect(find.byType(HActionBar), findsNothing);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    show(const ReviewState.failure(NetworkFailure()));
    await open(tester);

    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(2);
  });

  testWidgets('keeps "Enviar" within reach while the keyboard is open', (
    tester,
  ) async {
    show(ReviewState.success(appointment: done, rating: 5));
    // In the comment, the return key writes a new line: it closes nothing.
    await tester.pumpRouted(
      MediaQuery(
        data: const MediaQueryData(
          disableAnimations: true,
          viewInsets: EdgeInsets.only(bottom: 300),
        ),
        child: ReviewView(id: done.id, appointment: done),
      ),
    );

    final keyboardTop = tester.getSize(find.byType(Scaffold)).height - 300;
    expect(
      tester.getRect(find.widgetWithText(HButton, l10n.reviewSend)).bottom,
      lessThanOrEqualTo(keyboardTop),
    );
    expect(
      tester.widget<ListView>(find.byType(ListView)).keyboardDismissBehavior,
      ScrollViewKeyboardDismissBehavior.onDrag,
    );
  });

  testWidgets('asks for the stars first', (tester) async {
    await open(tester);

    expect(find.text(l10n.reviewTitle), findsOneWidget);
    expect(
      find.textContaining('Studio Bela Flor', findRichText: true),
      findsOneWidget,
    );
    expect(find.text(l10n.reviewWord('r5')), findsNothing);
    // Nothing to send without a star.
    expect(sendButton(tester).onPressed, isNull);

    await tester.tap(find.bySemanticsLabel(l10n.reviewStar(4)));
    verify(() => viewModel.setRating(4)).called(1);
  });

  testWidgets('shows the word of the rating and what she marked', (
    tester,
  ) async {
    show(
      ReviewState.success(
        appointment: done,
        rating: 5,
        praises: const {ReviewPraise.result},
      ),
    );
    await open(tester);

    expect(find.text(l10n.reviewWord('r5')), findsOneWidget);
    expect(
      tester
          .widget<HChip>(
            find.widgetWithText(HChip, l10n.reviewPraise('result')),
          )
          .selected,
      isTrue,
    );

    await tester.tap(find.text(l10n.reviewPraise('ambience')));
    verify(() => viewModel.togglePraise(ReviewPraise.ambience)).called(1);
  });

  testWidgets('sends the rating with what she wrote', (tester) async {
    show(ReviewState.success(appointment: done, rating: 5));
    await open(tester);

    await tester.enterText(find.byType(TextField), 'Adorei o resultado.');
    await tester.tap(find.text(l10n.reviewSend));

    verify(() => viewModel.submit(text: 'Adorei o resultado.')).called(1);
  });

  testWidgets('a photo only says so in the demonstration', (tester) async {
    await open(tester);

    await tester.ensureVisible(find.bySemanticsLabel(l10n.reviewAddPhoto));
    await tester.tap(find.bySemanticsLabel(l10n.reviewAddPhoto));
    await tester.pumpAndSettle();

    expect(find.text(l10n.reviewPhotoDemo), findsOneWidget);
  });

  testWidgets('shows the ring while it sends and why it failed', (
    tester,
  ) async {
    show(
      ReviewState.success(
        appointment: done,
        rating: 4,
        submitting: true,
        failure: const ServerFailure(),
      ),
    );
    await open(tester);

    expect(find.text(l10n.reviewSending), findsOneWidget);
    expect(find.text(l10n.reviewWord('r4')), findsOneWidget);
    expect(find.textContaining(l10n.reviewFailedLead), findsOneWidget);
  });

  testWidgets('holds the screen while it sends', (tester) async {
    show(ReviewState.success(appointment: done, rating: 4, submitting: true));
    final router = await openOverHome(tester);

    await tester.tap(find.byTooltip(l10n.portfolioClose));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(l10n.reviewSending), findsOneWidget);
    expect(routeShown('home'), findsNothing);
    expect(router.canPop(), isTrue);
  });

  testWidgets('a visit already rated says so instead of the form', (
    tester,
  ) async {
    show(ReviewState.unavailable(appointment: rated));
    final router = await open(tester);

    expect(find.text(l10n.reviewAlreadyTitle), findsOneWidget);
    expect(find.text(l10n.reviewAlreadyMessage), findsOneWidget);
    expect(find.byType(HRatingInput), findsNothing);
    expect(find.byType(HActionBar), findsNothing);

    await tester.tap(find.text(l10n.reviewSeeAppointments));
    await tester.pumpAndSettle();
    expect(router.uri.path, '/appointments');
    expect(router.uri.queryParameters['past'], 'true');
  });

  testWidgets('an appointment that did not happen cannot be rated', (
    tester,
  ) async {
    show(ReviewState.unavailable(appointment: friday));
    await open(tester);

    expect(find.text(l10n.reviewNotPossibleTitle), findsOneWidget);
    expect(find.text(l10n.reviewNotPossibleMessage), findsOneWidget);
    expect(find.text(l10n.tryAgain), findsNothing);
  });

  testWidgets('the X closes it: to the past ones when nothing is behind', (
    tester,
  ) async {
    final router = await open(tester);

    await tester.tap(find.bySemanticsLabel(l10n.portfolioClose));
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
    expect(router.uri.queryParameters['past'], 'true');
  });

  testWidgets('once sent, it closes', (tester) async {
    whenListen(
      viewModel,
      Stream.value(ReviewState.done(appointment: done.copyWith(rating: 5))),
      initialState: ReviewState.success(appointment: done, rating: 5),
    );
    final router = await open(tester);
    await tester.pumpAndSettle();

    expect(router.uri.path, '/appointments');
  });
}
