import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_photo_draft.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';
import '../../../../helpers/review_fixtures.dart';

class _MockViewModel extends MockCubit<ReviewState> implements ReviewViewModel;

void main() {
  late _MockViewModel viewModel;
  ReviewOrigin? openedFrom;

  void show(ReviewState state) => when(() => viewModel.state).thenReturn(state);

  ReviewSuccess form({
    int rating = 0,
    Set<ReviewHighlight> highlights = const {},
    String body = '',
    bool submitting = false,
    AppFailure? failure,
    List<ReviewPhotoDraft> photos = const [],
    bool authorized = false,
  }) => ReviewSuccess(
    context: canReview,
    draft: emptyDraft.copyWith(
      rating: rating,
      highlights: highlights,
      body: body,
      photos: photos,
      photosAuthorized: authorized,
    ),
    submitting: submitting,
    failure: failure,
  );

  setUpAll(() => registerFallbackValue(ReviewHighlight.service));

  setUp(() {
    viewModel = _MockViewModel();
    openedFrom = null;
    show(form());
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.submit()).thenAnswer((_) async {});
    when(() => viewModel.deleteReview()).thenAnswer((_) async {});
    getIt.registerFactoryParam<ReviewViewModel, String, ReviewOrigin?>((
      _,
      origin,
    ) {
      openedFrom = origin;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester, {Widget? around}) =>
      tester.pumpRouted(
        around ??
            const ReviewView(
              id: reviewAppointmentId,
              origin: ReviewOrigin.notification,
            ),
      );

  /// The screen over another one, as the list opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  HButton button(WidgetTester tester, String label) =>
      tester.widget<HButton>(find.widgetWithText(HButton, label));

  testWidgets('loads where it was opened from, with the skeleton', (
    tester,
  ) async {
    show(const ReviewState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    expect(openedFrom, ReviewOrigin.notification);
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    expect(find.byType(HSkeleton), findsWidgets);
    expect(find.byType(HActionBar), findsNothing);
  });

  testWidgets('offers a retry when it fails', (tester) async {
    show(const ReviewState.failure(NetworkFailure()));
    await open(tester);

    await tester.tap(find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(2);
  });

  testWidgets('a guest is invited to sign in', (tester) async {
    show(const ReviewState.guest());
    await open(tester);

    expect(find.text(l10n.accountOnlyTitle), findsOneWidget);
    await tester.tap(find.text(l10n.signInOrCreate));
    await tester.pumpAndSettle();
    expect(routeShown('sign-in'), findsOneWidget);
  });

  group('the form', () {
    testWidgets('asks for the stars first, and says why it cannot send', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(l10n.reviewTitle), findsOneWidget);
      expect(
        find.textContaining('Studio Bela Flor', findRichText: true),
        findsOneWidget,
      );
      expect(find.text(l10n.reviewNameNotice), findsOneWidget);
      expect(find.text(l10n.reviewBodyCounter(0, 500)), findsOneWidget);
      expect(find.text(l10n.reviewRatingNeeded), findsOneWidget);
      expect(button(tester, l10n.reviewSend).onPressed, isNull);
      // No photos yet: no statement either.
      expect(find.text(l10n.reviewPhotoStatement), findsNothing);

      await tester.tap(find.bySemanticsLabel(l10n.reviewStarSemantics(4)));
      verify(() => viewModel.setRating(4)).called(1);
    });

    testWidgets('the word of the rating, the highlights and sending', (
      tester,
    ) async {
      show(form(rating: 5, highlights: {ReviewHighlight.result}));
      await open(tester);

      expect(find.text(l10n.reviewRatingWord5), findsOneWidget);
      expect(find.text(l10n.reviewRatingNeeded), findsNothing);
      expect(
        tester
            .widget<HChip>(
              find.widgetWithText(HChip, l10n.reviewPraise('result')),
            )
            .selected,
        isTrue,
      );
      await tester.tap(find.text(l10n.reviewPraise('fair_price')));
      verify(() => viewModel.toggleHighlight(ReviewHighlight.fairPrice))
          .called(1);

      await tester.tap(find.text(l10n.reviewSend));
      verify(() => viewModel.submit()).called(1);
    });

    testWidgets('what she types goes to the draft, with the counter', (
      tester,
    ) async {
      show(form(rating: 4));
      await open(tester);

      await tester.enterText(find.byType(TextField), 'Adorei o resultado.');
      await tester.pump();

      verify(() => viewModel.setBody('Adorei o resultado.')).called(1);
      expect(find.text(l10n.reviewBodyCounter(19, 500)), findsOneWidget);
    });

    testWidgets('with a photo, the statement and why it cannot send', (
      tester,
    ) async {
      final photo = ReviewPhotoDraft(
        id: 'p1',
        large: Uint8List(1),
        small: Uint8List(1),
        width: 1,
        height: 1,
      );
      show(form(rating: 5, photos: [photo]));
      await open(tester);

      expect(find.text(l10n.reviewPhotoStatementNeeded), findsOneWidget);
      expect(button(tester, l10n.reviewSend).onPressed, isNull);
      await tester.tap(find.bySemanticsLabel(l10n.reviewPhotoStatement));
      verify(() => viewModel.setPhotosAuthorized(authorized: true)).called(1);
    });

    testWidgets('keeps "Enviar" within reach while the keyboard is open', (
      tester,
    ) async {
      show(form(rating: 5));
      await open(
        tester,
        around: const MediaQuery(
          data: MediaQueryData(
            disableAnimations: true,
            viewInsets: EdgeInsets.only(bottom: 300),
          ),
          child: ReviewView(id: reviewAppointmentId),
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

    testWidgets('sending locks everything, with the ring', (tester) async {
      show(
        form(
          rating: 4,
          submitting: true,
          highlights: {ReviewHighlight.service},
        ),
      );
      final router = await openOverHome(tester);

      expect(find.text(l10n.reviewSending), findsOneWidget);
      expect(button(tester, l10n.reviewSending).loading, isTrue);
      // The chips, the stars and the close button fade (the boards).
      final chip = find.widgetWithText(HChip, l10n.reviewPraise('service'));
      expect(tester.widget<HChip>(chip).disabled, isTrue);
      expect(
        tester.widget<HRatingInput>(find.byType(HRatingInput)).disabled,
        isTrue,
      );
      expect(
        tester.widget<HIconButton>(find.byType(HIconButton)).disabled,
        isTrue,
      );
      expect(find.bySemanticsLabel(l10n.reviewCloseLocked), findsOneWidget);
      await tester.tap(chip);
      await tester.tap(find.bySemanticsLabel(l10n.reviewStarSemantics(2)));
      verifyNever(() => viewModel.toggleHighlight(any()));
      verifyNever(() => viewModel.setRating(any()));

      await tester.tap(find.byTooltip(l10n.reviewCloseLocked));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(l10n.reviewSending), findsOneWidget);
      expect(routeShown('home'), findsNothing);
      expect(router.canPop(), isTrue);
    });

    testWidgets('a failure shows the notice and keeps what she did', (
      tester,
    ) async {
      show(form(rating: 4, failure: const ServerFailure()));
      await open(tester);

      expect(
        find.textContaining(l10n.reviewSendFailedLead, findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining(l10n.reviewSendFailedMessage, findRichText: true),
        findsOneWidget,
      );
      expect(find.text(l10n.reviewRatingWord4), findsOneWidget);
      expect(button(tester, l10n.reviewSend).onPressed, isNotNull);
    });

    testWidgets('a photo the database refused says so', (tester) async {
      show(
        form(
          rating: 4,
          failure: const ConflictFailure(
            code: ConflictCodes.reviewPhotoInvalid,
          ),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(l10n.reviewPhotoInvalid, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('without internet, the offline notice', (tester) async {
      show(form(rating: 4, failure: const NetworkFailure()));
      await open(tester);

      expect(
        find.textContaining(l10n.errorOfflineMessage, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('scrolled, the top bar shows the title', (tester) async {
      show(form(rating: 4));
      await open(
        tester,
        around: const MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: ReviewView(id: reviewAppointmentId),
        ),
      );
      expect(find.text(l10n.reviewTitle), findsOneWidget);
      expect(find.byType(Divider), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      // The big title went up; the bar shows it, over a line.
      expect(find.text(l10n.reviewTitle), findsWidgets);
      expect(find.byType(Divider), findsOneWidget);
    });

    testWidgets('the form that opens again shows its own draft', (
      tester,
    ) async {
      final states = StreamController<ReviewState>();
      addTearDown(states.close);
      whenListen(viewModel, states.stream, initialState: form(rating: 5));
      await open(tester);
      await tester.enterText(find.byType(TextField), 'O que ela tinha escrito');

      // Sent, "already reviewed", deleted: the form again, empty.
      states.add(ReviewState.reviewed(context: reviewed, review: myReview));
      await tester.pumpAndSettle();
      states.add(form());
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty,
      );

      // While the form stays, what she types is kept.
      await tester.enterText(find.byType(TextField), 'Novo');
      states.add(form(rating: 4));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Novo',
      );
    });

    testWidgets('once sent, it closes', (tester) async {
      whenListen(
        viewModel,
        Stream.value(ReviewState.done(review: myReview)),
        initialState: form(rating: 5),
      );
      final router = await open(tester);
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
      expect(router.uri.queryParameters['past'], 'true');
    });

    testWidgets('the X closes it: to "Anteriores" when nothing is behind', (
      tester,
    ) async {
      final router = await open(tester);

      await tester.tap(find.bySemanticsLabel(l10n.portfolioClose));
      await tester.pumpAndSettle();

      expect(router.uri.path, '/appointments');
      expect(router.uri.queryParameters['past'], 'true');
    });

    testWidgets('with the text of the phone at 2×, everything fits', (
      tester,
    ) async {
      show(form(rating: 5, failure: const ServerFailure()));
      await open(
        tester,
        around: const MediaQuery(
          data: MediaQueryData(
            textScaler: TextScaler.linear(2),
            disableAnimations: true,
          ),
          child: ReviewView(id: reviewAppointmentId),
        ),
      );

      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text(l10n.reviewNameNotice),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(l10n.reviewNameNotice), findsOneWidget);
    });

    testWidgets('the screen reader hears each star, and the targets are 48', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      show(form(rating: 3));
      await open(tester);

      for (var stars = 1; stars <= 5; stars++) {
        expect(
          find.bySemanticsLabel(l10n.reviewStarSemantics(stars)),
          findsOneWidget,
        );
      }
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  });

  group('already reviewed', () {
    testWidgets('shows her review, and deletes it once confirmed', (
      tester,
    ) async {
      show(ReviewState.reviewed(context: reviewed, review: myReview));
      await open(tester);

      expect(find.text(l10n.reviewReviewedTitle), findsOneWidget);
      expect(find.text(l10n.reviewReviewedOnProfile), findsOneWidget);
      expect(find.text('Lívia S.'), findsOneWidget);
      expect(find.text('LS'), findsOneWidget);
      expect(find.text(myReview.body!), findsOneWidget);
      expect(find.text(l10n.reviewPraise('service')), findsOneWidget);
      expect(find.text(l10n.reviewCannotEdit, findRichText: true), findsOne);
      expect(find.byType(HRatingInput), findsNothing);

      await tester.tap(find.text(l10n.reviewDelete));
      await tester.pumpAndSettle();
      expect(find.text(l10n.reviewDeleteTitle), findsOneWidget);
      expect(find.text(l10n.reviewDeleteMessage), findsOneWidget);

      // Keeping it deletes nothing.
      await tester.tap(find.text(l10n.reviewDeleteKeep));
      await tester.pumpAndSettle();
      verifyNever(() => viewModel.deleteReview());

      await tester.tap(find.text(l10n.reviewDelete));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.reviewDelete).last);
      await tester.pumpAndSettle();
      verify(() => viewModel.deleteReview()).called(1);
    });

    testWidgets('deleting locks the screen, and a failure says so', (
      tester,
    ) async {
      show(
        ReviewState.reviewed(
          context: reviewed,
          review: myReview,
          deleting: true,
        ),
      );
      final router = await openOverHome(tester);

      expect(button(tester, l10n.reviewDeleting).loading, isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(routeShown('home'), findsNothing);
      expect(router.canPop(), isTrue);

      show(
        ReviewState.reviewed(
          context: reviewed,
          review: myReview,
          failure: const ServerFailure(),
        ),
      );
      await open(tester);
      expect(
        find.textContaining(l10n.reviewDeleteFailedLead, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a review off the profile says why', (tester) async {
      show(
        ReviewState.reviewed(
          context: reviewed,
          review: myReview.copyWith(
            status: MyReviewStatus.takenDown,
            takenDownReason: 'Tinha o telefone de outra pessoa.',
          ),
        ),
      );
      await open(tester);
      expect(
        find.text(l10n.reviewTakenDown('Tinha o telefone de outra pessoa.')),
        findsOneWidget,
      );

      show(
        ReviewState.reviewed(
          context: reviewed,
          review: myReview.copyWith(
            status: MyReviewStatus.replaced,
            replacedByPublishedAt: reviewAt(12, 20),
          ),
        ),
      );
      await open(tester);
      expect(find.text(l10n.reviewReplaced('20 de dez.')), findsOneWidget);
    });
  });

  group('opened by a link, nothing to review', () {
    for (final (reason, title, message, action, past) in [
      (
        ReviewUnavailableReason.notYet,
        l10n.reviewNotYetTitle,
        l10n.reviewNotYet,
        l10n.reviewSeePast,
        true,
      ),
      (
        ReviewUnavailableReason.windowClosed,
        l10n.reviewWindowClosedTitle,
        l10n.reviewWindowClosedMessage,
        l10n.reviewSeePast,
        true,
      ),
      (
        ReviewUnavailableReason.notFound,
        l10n.reviewNotFoundTitle,
        l10n.reviewNotFoundMessage,
        l10n.reviewSeeAppointments,
        false,
      ),
      (
        ReviewUnavailableReason.notAllowed,
        l10n.reviewNotPossibleTitle,
        l10n.reviewNoLongerAllowed,
        l10n.reviewSeePast,
        true,
      ),
      (
        ReviewUnavailableReason.noLongerAllowed,
        l10n.reviewNotPossibleTitle,
        l10n.reviewNoLongerAllowed,
        l10n.reviewSeePast,
        true,
      ),
    ]) {
      testWidgets('${reason.name}: says why, with the way out', (tester) async {
        show(ReviewState.unavailable(reason: reason));
        final router = await open(tester);

        expect(find.text(title), findsOneWidget);
        expect(find.text(message), findsOneWidget);
        expect(find.byType(HActionBar), findsNothing);

        await tester.tap(find.text(action));
        await tester.pumpAndSettle();
        expect(router.uri.path, '/appointments');
        expect(router.uri.queryParameters['past'], past ? 'true' : null);
      });
    }
  });
}
