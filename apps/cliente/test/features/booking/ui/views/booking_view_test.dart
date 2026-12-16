import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/features/booking/booking_di.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_outcome.dart';
import 'package:horelia_cliente/features/booking/domain/entities/other_appointment.dart';
import 'package:horelia_cliente/features/booking/domain/entities/price_change.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/flow_c_fixtures.dart';
import '../../../../helpers/flow_d_fixtures.dart';
import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/pump_routed.dart';

class _MockViewModel extends MockCubit<BookingState>
    implements BookingViewModel;

void main() {
  late _MockViewModel viewModel;
  late BookingArgs? args;

  const offline = NetworkFailure();

  void show(BookingState state) =>
      when(() => viewModel.state).thenReturn(state);

  setUp(() {
    registerFallbackValue(november(13));
    registerFallbackValue(const ServiceChoice(service: escova));
    viewModel = _MockViewModel();
    args = null;
    show(bookingReady(step: BookingStep.professional));
    when(() => viewModel.load()).thenAnswer((_) async {});
    when(() => viewModel.next()).thenAnswer((_) async {});
    when(() => viewModel.back()).thenReturn(BookingBack.close);
    when(() => viewModel.changeTime()).thenAnswer((_) async {});
    when(() => viewModel.retryMonth()).thenAnswer((_) async {});
    when(() => viewModel.retrySlots()).thenAnswer((_) async {});
    when(() => viewModel.showNextMonth()).thenAnswer((_) async {});
    when(() => viewModel.showPreviousMonth()).thenAnswer((_) async {});
    when(() => viewModel.selectDay(any())).thenAnswer((_) async {});
    when(() => viewModel.chooseAlternative(any())).thenAnswer((_) async {});
    when(() => viewModel.refreshTimes()).thenAnswer((_) async {});
    when(() => viewModel.confirm())
        .thenAnswer((_) async => BookingConfirm.failed);
    getIt.registerFactoryParam<BookingViewModel, BookingArgs, void>((given, _) {
      args = given;
      return viewModel;
    });
  });

  tearDown(getIt.reset);

  Future<GoRouter> open(WidgetTester tester) => tester.pumpRouted(
    BookingView(
      slug: belaFlor.slug,
      services: const ['escova', 'manicure'],
      professionalId: 'ana',
    ),
  );

  /// The booking over another screen, as the profile of a place opens it.
  Future<GoRouter> openOverHome(WidgetTester tester) async {
    final router = await open(tester);
    router.go('/home');
    await tester.pumpAndSettle();
    unawaited(router.push<void>('/start'));
    await tester.pumpAndSettle();
    return router;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('loads what the link brings and shows the skeleton meanwhile', (
    tester,
  ) async {
    show(const BookingState.loading());
    await open(tester);

    verify(() => viewModel.load()).called(1);
    expect(args?.slug, belaFlor.slug);
    expect(args?.serviceCodes, ['escova', 'manicure']);
    expect(args?.professionalId, 'ana');
    await tester.pump(HoreliaMotion.loadingDelay);
    expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
  });

  testWidgets('offers to try again when the place does not load', (
    tester,
  ) async {
    show(const BookingState.failure(offline));
    await open(tester);
    clearInteractions(viewModel);

    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    await tap(tester, find.text(l10n.tryAgain));

    verify(() => viewModel.load()).called(1);
  });

  testWidgets('sends to Descobrir when the place is gone', (tester) async {
    show(const BookingState.failure(NotFoundFailure()));
    final router = await open(tester);

    expect(find.text(l10n.bookingPlaceMissingTitle), findsOneWidget);
    await tap(tester, find.text(l10n.bookingSeePlaces));

    expect(router.uri.path, '/discover');
  });

  testWidgets('sends to the services of the place when none was chosen', (
    tester,
  ) async {
    show(BookingState.noServices(slug: belaFlor.slug));
    final router = await open(tester);

    expect(find.text(l10n.bookingNoServicesTitle), findsOneWidget);
    await tap(tester, find.text(l10n.bookingSeeServices));

    expect(router.uri.path, '/places/${belaFlor.slug}');
  });

  group('"Agendar com" with no service', () {
    final picker = BookingPickService(
      place: belaFlor,
      professional: ana,
      services: const [escova, progressiva],
    );

    testWidgets('picks one of her services and goes on with her', (
      tester,
    ) async {
      show(picker);
      when(() => viewModel.chooseService(any())).thenAnswer((_) async {});
      await open(tester);

      expect(find.text(l10n.bookingPickServiceTitle), findsOneWidget);
      expect(
        find.text(l10n.bookingPickServiceLead('Ana Paula')),
        findsOneWidget,
      );
      expect(find.text('Escova modelada'), findsOneWidget);
      expect(find.text('Manicure em gel'), findsNothing);

      await tap(
        tester,
        find.bySemanticsLabel(l10n.serviceAdd('Escova modelada')),
      );
      verify(
        () => viewModel.chooseService(const ServiceChoice(service: escova)),
      ).called(1);

      // A service with options opens on its own screen first.
      await tap(
        tester,
        find.bySemanticsLabel(l10n.serviceAdd(progressiva.name)),
      );
      expect(routeShown('service progressiva'), findsOneWidget);
      await tap(tester, routeShown('service progressiva'));
      verify(() => viewModel.chooseService(serviceFromScreen)).called(1);
    });

    testWidgets('closes on back', (tester) async {
      show(picker);
      final router = await open(tester);

      await tap(tester, find.byTooltip(l10n.back));

      expect(router.uri.path, '/places/${belaFlor.slug}');
    });
  });

  group('"Com quem?"', () {
    testWidgets('shows the service, no preference and who does it', (
      tester,
    ) async {
      await open(tester);

      expect(find.text(l10n.bookingStep(1, 3)), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          l10n.bookingProgressLabel(1, 3, l10n.bookingWhoTitle),
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.bookingServiceCount(1, 2)), findsOneWidget);
      expect(find.text('Ana Paula'), findsOneWidget);
      expect(find.text('Juliana'), findsOneWidget);
      expect(find.text('Hoje às 15:00'), findsOneWidget);
      expect(find.text('Amanhã às 10:00'), findsOneWidget);
      expect(find.text(l10n.bookingWithNoPreference), findsOneWidget);
    });

    testWidgets('picks a professional or no preference, and goes on', (
      tester,
    ) async {
      show(
        bookingReady(
          step: BookingStep.professional,
          draft: bookingDraft(first: ana),
        ),
      );
      await open(tester);

      expect(find.text(l10n.bookingWith('Ana Paula')), findsOneWidget);
      await tap(tester, find.text('Juliana'));
      await tap(tester, find.text(l10n.bookingNoPreference));
      await tap(tester, find.text(l10n.bookingContinue));

      verify(() => viewModel.selectProfessional(juliana)).called(1);
      verify(() => viewModel.selectProfessional(null)).called(1);
      verify(() => viewModel.next()).called(1);
    });

    testWidgets('closes on back when there is no step before', (tester) async {
      final router = await open(tester);

      await tap(tester, find.byTooltip(l10n.back));

      verify(() => viewModel.back()).called(1);
      // Opened by a link, with nothing under it: the place.
      expect(router.uri.path, '/places/${belaFlor.slug}');
    });

    testWidgets('stays on back when the view model walks a step back', (
      tester,
    ) async {
      show(bookingReady(step: BookingStep.professional, lineIndex: 1));
      when(() => viewModel.back()).thenReturn(BookingBack.stepped);
      final router = await open(tester);

      await tap(tester, find.byTooltip(l10n.back));

      expect(router.uri.path, '/start');
      expect(find.text(l10n.bookingServiceCount(2, 2)), findsOneWidget);
    });
  });

  group('"Quando fica bom?"', () {
    testWidgets('waits for the calendar and offers to try again', (
      tester,
    ) async {
      show(bookingReady(step: BookingStep.schedule, monthLoading: true));
      await open(tester);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);

      show(bookingReady(step: BookingStep.schedule, failure: offline));
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      await tap(tester, find.text(l10n.tryAgain));

      verify(() => viewModel.retryMonth()).called(1);
    });

    testWidgets('picks a day and a time and goes on', (tester) async {
      show(scheduleOnFriday);
      await open(tester);

      expect(find.text(l10n.bookingStep(2, 3)), findsOneWidget);
      expect(find.text(l10n.slotsFree(9)), findsOneWidget);
      expect(find.text('Sex, 13 nov · 15:00'), findsOneWidget);
      expect(find.text(l10n.bookingEndsAt('17:00')), findsOneWidget);

      await tap(tester, find.bySemanticsLabel(RegExp('^16, ')));
      await tap(tester, find.text('16:30'));
      await tap(tester, find.byTooltip(l10n.calendarNext));
      await tap(tester, find.text(l10n.bookingContinue));

      verify(() => viewModel.selectDay(november(16))).called(1);
      verify(() => viewModel.selectSlot(november(13, 16, 30))).called(1);
      verify(() => viewModel.showNextMonth()).called(1);
      verify(() => viewModel.next()).called(1);
    });

    testWidgets('keeps every day 48 wide on a phone 360 wide', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      show(scheduleOnFriday);
      await open(tester);

      final day = tester.getRect(find.bySemanticsLabel(RegExp('^16, ')));
      expect(day.width, greaterThanOrEqualTo(HoreliaSizes.touchTarget));
      expect(day.height, HoreliaSizes.touchTarget);
      // Only the calendar takes room from the margin: the times keep it.
      expect(
        tester.getTopLeft(find.byType(HMonthCalendar)).dx +
            HMonthCalendar.marginFor(360, HoreliaSpacing.listMargin),
        lessThan(
          tester
              .getTopLeft(find.byType(HTimeSlotGroup<ZonedDateTime>).first)
              .dx,
        ),
      );
      expect(
        tester.getTopLeft(find.byType(HTimeSlotGroup<ZonedDateTime>).first).dx,
        HoreliaSpacing.listMargin,
      );
    });

    testWidgets('asks for a day, then for a time, before going on', (
      tester,
    ) async {
      show(bookingReady(step: BookingStep.schedule, month: novemberMonth));
      await open(tester);
      expect(find.text(l10n.reschedulePick), findsOneWidget);
      expect(tester.widget<HButton>(find.byType(HButton)).onPressed, isNull);

      show(
        bookingReady(
          step: BookingStep.schedule,
          month: novemberMonth,
          day: november(13),
        ),
      );
      await tester.pumpWidget(const SizedBox());
      await open(tester);
      expect(find.text(l10n.reschedulePickSlot), findsOneWidget);
      await tester.pump(HoreliaMotion.loadingDelay);
      expect(find.bySemanticsLabel(l10n.loading), findsOneWidget);
    });

    testWidgets('offers to load the times of the day again', (tester) async {
      show(
        bookingReady(
          step: BookingStep.schedule,
          month: novemberMonth,
          day: november(13),
          slotsFailure: offline,
          failure: offline,
        ),
      );
      await open(tester);

      expect(
        find.textContaining(l10n.errorOfflineTitle, findRichText: true),
        findsNWidgets(2),
      );
      await tap(tester, find.text(l10n.tryAgain));

      verify(() => viewModel.retrySlots()).called(1);
    });

    testWidgets('on a full day offers the closest times and the waitlist', (
      tester,
    ) async {
      show(scheduleOnFullDay);
      final router = await open(tester);

      expect(find.text(l10n.dayFullTitle('Sábado', 14)), findsOneWidget);
      expect(find.text(l10n.bookingDayFullMessage), findsOneWidget);
      expect(find.text('Segunda, 16 nov · 09:00'), findsOneWidget);
      await tap(tester, find.text(l10n.bookingChoose).first);
      verify(() => viewModel.chooseAlternative(november(13, 15))).called(1);

      await tap(tester, find.text(l10n.bookingJoinWaitlistOf('sábado')));
      expect(routeShown('waitlist'), findsNothing);
      expect(find.textContaining('route:waitlist'), findsOneWidget);
      expect(router.uri.path, '/start');
    });

    testWidgets('says so when a full day has nothing close to offer', (
      tester,
    ) async {
      show(scheduleOnFullDay.copyWith(alternatives: const []));
      await open(tester);

      expect(find.text(l10n.bookingDayFullAlone), findsOneWidget);
      expect(find.text(l10n.bookingChoose), findsNothing);
    });
  });

  group('review', () {
    testWidgets('shows the booking and changes the time or the note', (
      tester,
    ) async {
      show(reviewOfFriday);
      await open(tester);

      expect(find.text(l10n.bookingStep(3, 3)), findsOneWidget);
      expect(find.text('Sexta, 13 de novembro'), findsOneWidget);
      expect(
        find.text(l10n.bookingTimeRange('15:00', '17:00')),
        findsOneWidget,
      );
      expect(find.text('15:45'), findsOneWidget);
      expect(find.text('Bianca · 1h15'), findsOneWidget);
      expect(find.text(const Money.fromReais(145).format()), findsOneWidget);
      expect(find.text(l10n.bookingCancelPolicy(24)), findsOneWidget);

      await tap(tester, find.text(l10n.bookingChangeTime));
      await tester.enterText(find.byType(EditableText), 'alergia a acetona');

      verify(() => viewModel.changeTime()).called(1);
      verify(() => viewModel.setNote('alergia a acetona')).called(1);
    });

    testWidgets('writes "sem preferência" for a service with nobody chosen', (
      tester,
    ) async {
      show(
        reviewOfFriday.copyWith(
          draft: bookingDraft(first: ana, start: november(13, 15)),
        ),
      );
      await open(tester);

      expect(
        find.text(l10n.bookingLineDetail(l10n.bookingNoPreference, '1h15')),
        findsOneWidget,
      );
    });

    testWidgets('confirms, and shows why it did not work', (tester) async {
      show(reviewOfFriday.copyWith(failure: offline));
      await open(tester);

      expect(
        find.textContaining(l10n.errorOfflineTitle, findRichText: true),
        findsOneWidget,
      );
      await tap(tester, find.text(l10n.bookingConfirm));

      verify(() => viewModel.confirm()).called(1);
    });

    testWidgets('shows the button busy while it books', (tester) async {
      show(reviewOfFriday.copyWith(submitting: true));
      await open(tester);

      expect(tester.widget<HButton>(find.byType(HButton).last).loading, isTrue);
    });

    testWidgets('holds the screen and the choices while it books', (
      tester,
    ) async {
      show(reviewOfFriday.copyWith(submitting: true));
      when(() => viewModel.back()).thenReturn(BookingBack.busy);
      final router = await openOverHome(tester);

      // Neither the button nor the gesture closes it.
      await tap(tester, find.byTooltip(l10n.back));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
      expect(routeShown('home'), findsNothing);
      expect(router.canPop(), isTrue);
      verify(() => viewModel.back()).called(2);
      expect(
        tester.widget<HLink>(find.byType(HLink)).onPressed,
        isNull,
        reason: '"Trocar" waits for the answer',
      );
      expect(tester.widget<HTextField>(find.byType(HTextField)).enabled, false);
    });

    testWidgets('lets the gesture close the first step', (tester) async {
      await openOverHome(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(routeShown('home'), findsOneWidget);
    });

    testWidgets('walks a step back on the gesture', (tester) async {
      show(reviewOfFriday);
      when(() => viewModel.back()).thenReturn(BookingBack.stepped);
      await openOverHome(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      verify(() => viewModel.back()).called(1);
      expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    });

    testWidgets('sends a guest to sign in over the review', (tester) async {
      show(reviewOfFriday);
      when(() => viewModel.confirm())
          .thenAnswer((_) async => BookingConfirm.needsSignIn);
      final router = await open(tester);

      await tap(tester, find.text(l10n.bookingConfirm));

      expect(routeShown('sign-in'), findsOneWidget);
      // Over the review, which stays under it as she left it.
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    });

    testWidgets('goes to the result once booked', (tester) async {
      final outcome = BookingOutcome(
        appointment: appointmentAt(november(13, 15), id: 'novo'),
      );
      whenListen(
        viewModel,
        Stream<BookingState>.value(BookingState.done(outcome: outcome)),
        initialState: reviewOfFriday,
      );
      final router = await open(tester);
      await tester.pumpAndSettle();

      expect(routeShown('booked novo'), findsOneWidget);
      // In place of the booking: back does not return to the review.
      expect(router.canPop(), isFalse);
    });
  });

  group('a time that was taken', () {
    testWidgets('offers the closest times, the waitlist and the calendar', (
      tester,
    ) async {
      show(fridayTaken);
      await open(tester);

      expect(find.text(l10n.bookingTakenTitle), findsOneWidget);
      expect(
        find.text(l10n.bookingTakenMessage('15:00', 'sexta')),
        findsOneWidget,
      );
      expect(find.text(l10n.bookingSameDay), findsNWidgets(2));
      expect(find.text(l10n.bookingSameTimeLater(3)), findsOneWidget);
      expect(find.text(l10n.bookingStep(3, 3)), findsNothing);

      await tap(tester, find.text(l10n.bookingChoose).last);
      await tap(tester, find.text(l10n.bookingSeeAllTimes));
      await tap(tester, find.text(l10n.waitlistJoin));

      verify(() => viewModel.chooseAlternative(november(16, 15))).called(1);
      verify(() => viewModel.changeTime()).called(1);
      expect(find.textContaining('route:waitlist'), findsOneWidget);
    });

    testWidgets('says so when there is nothing close to offer', (tester) async {
      show(fridayTaken.copyWith(alternatives: const []));
      await open(tester);

      expect(find.text(l10n.bookingNoAlternatives), findsOneWidget);
    });
  });

  group('refusals of the agenda (spec 005)', () {
    testWidgets('a sign-up still to finish goes to it over the review', (
      tester,
    ) async {
      show(reviewOfFriday);
      when(() => viewModel.confirm())
          .thenAnswer((_) async => BookingConfirm.needsProfile);
      final router = await open(tester);

      await tap(tester, find.text(l10n.bookingConfirm));

      expect(routeShown('sign-up'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(l10n.bookingReviewTitle), findsOneWidget);
    });

    testWidgets('the limit of the place says the number', (tester) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.bookingLimitReached,
            cause: BookingLimit(3),
          ),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(l10n.bookingLimitLead, findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          l10n.bookingLimitReachedMessage(3),
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a price changed after the review says the new total '
        '(spec 009, US-097)', (tester) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.priceChanged,
            cause: PriceChange(Money.fromCents(7500)),
          ),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(
          l10n.bookingPriceChanged(const Money.fromCents(7500).format()),
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.bookingConfirm), findsOneWidget);
      // The note stays to write: nothing of the review is lost.
      expect(
        find.textContaining(l10n.bookingNoteLabel, findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a price changed without the total still says so', (
      tester,
    ) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(code: ConflictCodes.priceChanged),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(
          l10n.bookingPriceChangedNoTotal,
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('the limit without a number still explains it', (tester) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.bookingLimitReached,
          ),
        ),
      );
      await open(tester);

      expect(
        find.textContaining(
          l10n.bookingLimitReachedNoCount,
          findRichText: true,
        ),
        findsOneWidget,
      );
    });

    testWidgets('a time of hers at the same hour links to Agendamentos', (
      tester,
    ) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(code: ConflictCodes.clientOverlap),
        ),
      );
      final router = await open(tester);

      expect(
        find.textContaining(l10n.bookingOverlapLead, findRichText: true),
        findsOneWidget,
      );
      await tap(tester, find.text(l10n.bookingSeeAppointments));

      expect(router.uri.path, '/appointments');
    });

    testWidgets('a time of hers the agenda named links to it', (tester) async {
      show(
        reviewOfFriday.copyWith(
          failure: const ConflictFailure(
            code: ConflictCodes.clientOverlap,
            cause: OtherAppointment('a-other'),
          ),
        ),
      );
      await open(tester);

      await tap(tester, find.text(l10n.bookingSeeOtherAppointment));

      expect(routeShown('appointment a-other'), findsOneWidget);
    });

    testWidgets('a note too long is an error on the field, text kept', (
      tester,
    ) async {
      show(
        reviewOfFriday.copyWith(
          draft: fridayDraft.copyWith(note: 'tenho alergia a acetona'),
          failure: const ConflictFailure(code: ConflictCodes.noteTooLong),
        ),
      );
      await open(tester);

      expect(find.text(l10n.bookingNoteTooLong), findsOneWidget);
      expect(find.text('tenho alergia a acetona'), findsOneWidget);
      expect(find.text(l10n.bookingFailedLead), findsNothing);
    });

    testWidgets('a place that stopped taking bookings leads to Início', (
      tester,
    ) async {
      show(
        const BookingState.failure(
          ConflictFailure(code: ConflictCodes.establishmentUnavailable),
        ),
      );
      final router = await open(tester);

      expect(find.text(l10n.bookingPlaceUnavailableTitle), findsOneWidget);
      await tap(tester, find.text(l10n.bookingGoHome));

      expect(router.uri.path, '/home');
    });

    testWidgets('a service that left sends to the services again', (
      tester,
    ) async {
      show(BookingState.noServices(slug: belaFlor.slug, serviceLeft: true));
      await open(tester);

      expect(find.text(l10n.bookingServiceLeftTitle), findsOneWidget);
      expect(find.text(l10n.bookingSeeServices), findsOneWidget);
    });

    testWidgets('a professional who left asks to choose again', (tester) async {
      show(
        bookingReady(step: BookingStep.professional)
            .copyWith(notice: BookingNotice.professionalLeft),
      );
      await open(tester);

      expect(
        find.textContaining(
          l10n.bookingProfessionalLeftNotice,
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.bookingNoPreference), findsWidgets);
    });

    testWidgets('without "sem preferência" she has to choose someone', (
      tester,
    ) async {
      show(
        bookingReady(step: BookingStep.professional).copyWith(
          noPreferenceAllowed: false,
          notice: BookingNotice.noPreferenceOff,
        ),
      );
      await open(tester);
      clearInteractions(viewModel);

      expect(
        find.textContaining(
          l10n.bookingNoPreferenceOffNotice,
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text(l10n.bookingWithNoPreference), findsNothing);
      await tap(tester, find.text(l10n.bookingContinue));

      verifyNever(() => viewModel.next());
    });
  });

  testWidgets('asks the free times again when the app comes back', (
    tester,
  ) async {
    show(scheduleOnFriday);
    await open(tester);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    verify(() => viewModel.refreshTimes()).called(1);
  });
}
