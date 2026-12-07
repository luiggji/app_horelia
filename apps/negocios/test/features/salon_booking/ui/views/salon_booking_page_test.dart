import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/reschedule.dart';
import 'package:horelia_negocios/features/salon_booking/domain/repositories/salon_booking_repository.dart';
import 'package:horelia_negocios/features/salon_booking/ui/views/salon_booking_page.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../../../../helpers/test_app.dart';
import '../../booking_fixtures.dart';

const _salon = '/e/${DemoIds.belaFlor}';

Future<GoRouter> _open(
  WidgetTester tester,
  String location, {
  Size size = wideScreen,
  double textScale = 1,
  FutureOr<void> Function()? override,
}) async {
  await setUpApp();
  await override?.call();
  await getIt<SessionListenable>().start();
  useScreen(tester, size);
  final router = createRouter(
    session: getIt<SessionListenable>(),
    initialLocation: location,
  );
  addTearDown(router.dispose);
  await tester.pumpRouter(router, textScale: textScale);
  await tester.settle();
  return router;
}

String _path(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.settle();
  await tester.tap(finder);
  await tester.settle();
}

void main() {
  testWidgets('the client step lists the recent clients', (tester) async {
    await _open(tester, '$_salon/book');
    expect(find.byType(SalonBookingPage), findsOneWidget);
    expect(find.text(l10n.bookClientTitle), findsOneWidget);
    expect(find.text('Fernanda Lima'), findsOneWidget);
    expect(find.text(l10n.bookSummaryTitle), findsOneWidget);
  });

  testWidgets('books a free slot from the start to the agenda', (tester) async {
    final router = await _open(tester, '$_salon/book?date=2026-12-01');
    await _tapText(tester, 'Dona Cida');
    await _tapText(tester, l10n.bookContinue);
    expect(find.text(l10n.bookServicesHint), findsOneWidget);
    await _tapText(tester, 'Escova modelada');
    await _tapText(tester, l10n.bookContinue);
    expect(find.text(l10n.bookTimeTitle), findsWidgets);
    expect(find.textContaining('dezembro'), findsWidgets);
    final slot = find.byType(HTimeSlotGroup<DateTime>);
    expect(slot, findsWidgets);
    final first = find
        .descendant(
          of: slot.first,
          matching: find.textContaining(RegExp(r'^\d\d:\d\d$')),
        )
        .first;
    await tester.ensureVisible(first);
    await tester.tap(first);
    await tester.settle();
    await _tapText(tester, l10n.bookContinue);
    expect(find.text(l10n.bookReviewTitle), findsOneWidget);
    expect(find.text(l10n.bookReviewNoApp), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'janela');
    await tester.settle();
    final book = find.widgetWithText(HButton, l10n.bookAction);
    await tester.ensureVisible(book);
    await tester.tap(book);
    await tester.settle();
    expect(_path(router), startsWith('$_salon/appointments/'));
    expect(find.byType(AgendaPage), findsOneWidget);
    expect(find.text(l10n.bookDone('Dona Cida')), findsOneWidget);
  });

  testWidgets('a professional of the link who is not of the salon', (
    tester,
  ) async {
    final router = await _open(
      tester,
      '$_salon/book?staff=0f0f0f0f-0000-4000-8000-000000000000',
    );
    expect(find.text(l10n.bookInvalidStaffTitle), findsOneWidget);
    await _tapText(tester, l10n.bookBackToAgenda);
    expect(_path(router), '$_salon/agenda');
  });

  testWidgets('the arrow of the first step goes to the agenda', (tester) async {
    final router = await _open(tester, '$_salon/book');
    await tester.tap(find.bySemanticsLabel(l10n.bookBackToAgenda));
    await tester.settle();
    expect(_path(router), '$_salon/agenda');
  });

  testWidgets('a salon without services on the air: empty', (tester) async {
    await _open(
      tester,
      '$_salon/book',
      override: () async {
        final repository = FakeSalonBookingRepository()
          ..catalogResult = Success(catalogOf(services: []));
        getIt
          ..unregister<SalonBookingRepository>()
          ..registerSingleton<SalonBookingRepository>(repository);
      },
    );
    expect(find.text(l10n.bookEmptyTitle), findsOneWidget);
  });

  testWidgets('offline: the failure with "Tentar de novo"', (tester) async {
    await _open(
      tester,
      '$_salon/book',
      override: () async {
        final repository = FakeSalonBookingRepository()
          ..catalogResult = const Failure(NetworkFailure());
        getIt
          ..unregister<SalonBookingRepository>()
          ..registerSingleton<SalonBookingRepository>(repository);
      },
    );
    expect(find.text(l10n.errorOfflineTitle), findsOneWidget);
    expect(find.text(l10n.retry), findsOneWidget);
  });

  testWidgets('the client and the services fit text at 2.0 on a phone', (
    tester,
  ) async {
    await _open(tester, '$_salon/book', size: phoneScreen, textScale: 2);
    expect(tester.takeException(), isNull);
    await _tapText(tester, 'Dona Cida');
    await _tapText(tester, l10n.bookContinue);
    await _tapText(tester, 'Coloração');
    expect(tester.takeException(), isNull);
    final back = find.widgetWithIcon(HIconButton, HoreliaIcons.back);
    await tester.ensureVisible(back);
    await tester.tap(back);
    await tester.settle();
    expect(find.text(l10n.bookClientTitle), findsOneWidget);
    await _tapText(tester, l10n.bookNewClient);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on a phone, the steps one under the other', (tester) async {
    await _open(tester, '$_salon/book', size: phoneScreen);
    expect(find.text(l10n.bookClientTitle), findsOneWidget);
    await _tapText(tester, 'Dona Cida');
    await _tapText(tester, l10n.bookContinue);
    expect(find.text(l10n.bookServicesHint), findsOneWidget);
  });

  group('"Cliente nova" (NGW-20)', () {
    testWidgets('a new record is chosen and the step goes on', (tester) async {
      await _open(tester, '$_salon/book');
      await _tapText(tester, l10n.bookNewClient);
      expect(find.text(l10n.bookNewClientIntro), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'Joana Dias');
      await tester.enterText(find.byType(TextField).at(1), '43911112222');
      await tester.settle();
      await _tapText(tester, l10n.bookNewClientCreate);
      expect(find.text('Joana Dias'), findsWidgets);
      expect(find.text(l10n.bookClientTitle), findsOneWidget);
    });

    testWidgets('errors under the fields, then the record with the phone', (
      tester,
    ) async {
      await _open(tester, '$_salon/book');
      await _tapText(tester, l10n.bookNewClient);
      await _tapText(tester, l10n.bookNewClientCreate);
      expect(find.text(l10n.bookNameRequired), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'Cida');
      await tester.enterText(find.byType(TextField).at(1), '(43) 98888-7777');
      await tester.settle();
      await _tapText(tester, l10n.bookNewClientCreate);
      expect(find.text(l10n.bookPhoneExists('Dona Cida')), findsOneWidget);
      await _tapText(tester, l10n.bookUseExisting);
      expect(find.text(l10n.bookClientTitle), findsOneWidget);
    });

    testWidgets('back to the search keeps what was typed', (tester) async {
      await _open(tester, '$_salon/book');
      await tester.enterText(find.byType(TextField).first, 'Marta');
      await tester.settle();
      await _tapText(tester, l10n.bookNewClient);
      expect(find.text('Marta'), findsOneWidget);
      await _tapText(tester, l10n.bookNewClientBackToSearch);
      expect(find.text(l10n.bookClientTitle), findsOneWidget);
    });
  });

  group('the time and the fit-in (NGW-22, NGW-23)', () {
    testWidgets('a fit-in before the hours asks once, then books', (
      tester,
    ) async {
      final router = await _toTime(tester);
      await _fitInAt(tester, '07:00');
      expect(find.text(l10n.agendaFitIn), findsWidgets);
      await _book(tester);
      expect(find.text(l10n.bookOutsideHours('Ana Paula')), findsOneWidget);
      expect(find.text(l10n.bookConfirmBody), findsOneWidget);
      await _tapText(tester, l10n.bookConfirmYes);
      expect(_path(router), startsWith('$_salon/appointments/'));
    });

    testWidgets('"Escolher outro horário" goes back to the time', (
      tester,
    ) async {
      await _toTime(tester);
      await _fitInAt(tester, '07:00');
      await _book(tester);
      await _tapText(tester, l10n.bookConfirmNo);
      expect(find.text(l10n.bookConfirmBody), findsNothing);
      expect(find.text(l10n.bookFitInStart), findsOneWidget);
    });

    testWidgets('a fit-in on top of something lists it', (tester) async {
      final router = await _toTime(tester);
      await _fitInAt(tester, '07:00');
      await _book(tester);
      await _tapText(tester, l10n.bookConfirmYes);
      expect(_path(router), startsWith('$_salon/appointments/'));
      // Again, over the same minutes.
      router.go('$_salon/book?date=2026-12-01');
      await tester.settle();
      await _tapText(tester, 'Dona Cida');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, 'Escova modelada');
      await _tapText(tester, 'Ana Paula');
      await _tapText(tester, l10n.bookContinue);
      await _fitInAt(tester, '07:15');
      await _book(tester);
      expect(find.text(l10n.bookConflict), findsOneWidget);
      expect(find.textContaining('Dona Cida'), findsWidgets);
      expect(find.text(l10n.bookConflictFoot), findsOneWidget);
    });

    testWidgets('a start typed wrong says so', (tester) async {
      await _toTime(tester);
      await _tapText(tester, l10n.bookFitIn);
      await tester.enterText(find.byType(TextField).first, '25:00');
      await tester.settle();
      expect(find.text(l10n.bookFitInInvalid), findsOneWidget);
    });

    testWidgets('a start in the past is refused with why', (tester) async {
      await _open(tester, '$_salon/book');
      await _tapText(tester, 'Dona Cida');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, 'Escova modelada');
      await _tapText(tester, 'Ana Paula');
      await _tapText(tester, l10n.bookContinue);
      await _fitInAt(tester, '09:00');
      await _book(tester);
      expect(find.text(l10n.bookRefusalStartInPast), findsOneWidget);
    });

    testWidgets('a day without slots offers the fit-in', (tester) async {
      await _open(
        tester,
        '$_salon/book?date=2026-12-08',
        override: () async {
          final repository = FakeSalonBookingRepository()
            ..slotsResult = const Success([]);
          getIt
            ..unregister<SalonBookingRepository>()
            ..registerSingleton<SalonBookingRepository>(repository);
        },
      );
      await _tapText(tester, 'Dona Cida');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, 'Manicure em gel');
      await _tapText(tester, l10n.bookContinue);
      expect(find.text(l10n.bookNoSlots), findsOneWidget);
      await _tapText(tester, l10n.bookUseFitIn);
      expect(find.text(l10n.bookFitInStart), findsOneWidget);
      expect(find.text(l10n.bookFitInStaffRequired), findsOneWidget);
    });
  });

  group('the review (NGW-23)', () {
    late FakeSalonBookingRepository repository;

    Future<void> review(
      WidgetTester tester, {
      Size size = wideScreen,
      double textScale = 1,
    }) async {
      await _open(
        tester,
        '$_salon/book?date=2026-12-08',
        size: size,
        textScale: textScale,
        override: () async {
          repository = FakeSalonBookingRepository();
          getIt
            ..unregister<SalonBookingRepository>()
            ..registerSingleton<SalonBookingRepository>(repository);
        },
      );
      await _tapText(tester, 'Dona Cida');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, 'Manicure em gel');
      await _tapText(tester, 'Carla');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, '10:00');
      await _tapText(tester, l10n.bookContinue);
    }

    testWidgets('slot_unavailable shows the three nearest', (tester) async {
      await review(tester);
      repository.submitResults.add(
        const Failure(ConflictFailure(code: ConflictCodes.slotUnavailable)),
      );
      await _book(tester);
      expect(find.text(l10n.bookNearest), findsOneWidget);
      expect(find.text('13:00'), findsOneWidget);
    });

    testWidgets('client_overlap says when her other appointment is', (
      tester,
    ) async {
      await review(tester);
      repository.submitResults.add(
        const Failure(
          ConflictFailure(
            code: ConflictCodes.clientOverlap,
            detail: '2026-12-08T13:00:00.000Z',
          ),
        ),
      );
      await _book(tester);
      expect(
        find.text(l10n.bookClientOverlap('Dona Cida', '10:00')),
        findsOneWidget,
      );
      // The note and the choices stay (rule 13).
      expect(find.text(l10n.bookReviewTitle), findsOneWidget);
    });

    testWidgets('while it sends, the arrow and the steps wait', (tester) async {
      final answer = Completer<Result<BookingOutcome>>();
      await _open(
        tester,
        '$_salon/book?date=2026-12-08',
        override: () async {
          repository = FakeSalonBookingRepository();
          getIt
            ..unregister<SalonBookingRepository>()
            ..registerSingleton<SalonBookingRepository>(
              _SlowRepository(repository, answer.future),
            );
        },
      );
      await _tapText(tester, 'Dona Cida');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, 'Manicure em gel');
      await _tapText(tester, l10n.bookContinue);
      await _tapText(tester, '10:00');
      await _tapText(tester, l10n.bookContinue);
      await _book(tester);
      expect(find.text(l10n.bookSubmitting), findsOneWidget);
      final back = tester.widget<HIconButton>(
        find.widgetWithIcon(HIconButton, HoreliaIcons.back),
      );
      expect(back.onPressed, isNull);
      final change = tester.widget<HButton>(
        find.widgetWithText(HButton, l10n.bookChange),
      );
      expect(change.onPressed, isNull);
      answer.complete(const Failure(NetworkFailure()));
      await tester.settle();
      expect(find.text(l10n.errorOfflineMessage), findsWidgets);
      expect(
        tester
            .widget<HIconButton>(
              find.widgetWithIcon(HIconButton, HoreliaIcons.back),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('the time fits text at 2.0 on a phone', (tester) async {
      await _toTime(tester, size: phoneScreen, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.bookFitIn), findsOneWidget);
    });

    testWidgets('fits text at 2.0 on a phone', (tester) async {
      await review(tester, size: phoneScreen, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text(l10n.bookReviewTitle), findsOneWidget);
    });
  });
}

/// Opens "Marcar" for Dona Cida with "Escova modelada" by Ana Paula on the
/// step of the time, on Tuesday 1 December.
Future<GoRouter> _toTime(
  WidgetTester tester, {
  Size size = wideScreen,
  double textScale = 1,
  FutureOr<void> Function()? override,
}) async {
  final router = await _open(
    tester,
    '$_salon/book?date=2026-12-01',
    size: size,
    textScale: textScale,
    override: override,
  );
  await _tapText(tester, 'Dona Cida');
  await _tapText(tester, l10n.bookContinue);
  await _tapText(tester, 'Escova modelada');
  await _tapText(tester, 'Ana Paula');
  await _tapText(tester, l10n.bookContinue);
  return router;
}

Future<void> _fitInAt(WidgetTester tester, String time) async {
  await _tapText(tester, l10n.bookFitIn);
  await tester.enterText(find.byType(TextField).first, time);
  await tester.settle();
  await _tapText(tester, l10n.bookContinue);
}

Future<void> _book(WidgetTester tester) async {
  final book = find.widgetWithText(HButton, l10n.bookAction);
  await tester.ensureVisible(book);
  await tester.tap(book);
  await tester.settle();
}

/// A repository whose sending waits for its answer.
class _SlowRepository implements SalonBookingRepository {
  _SlowRepository(this._inner, this._answer);

  final FakeSalonBookingRepository _inner;
  final Future<Result<BookingOutcome>> _answer;

  @override
  Future<Result<BookingCatalog>> catalog(String establishmentId) =>
      _inner.catalog(establishmentId);

  @override
  Future<Result<MonthAvailability>> month(
    String establishmentId,
    List<BookingLine> lines, {
    required int year,
    required int month,
  }) => _inner.month(establishmentId, lines, year: year, month: month);

  @override
  Future<Result<List<DateTime>>> slots(
    String establishmentId,
    List<BookingLine> lines,
    SalonDate date,
  ) => _inner.slots(establishmentId, lines, date);

  @override
  Future<Result<List<DateTime>>> nearest(
    String establishmentId,
    List<BookingLine> lines,
    DateTime around,
  ) => _inner.nearest(establishmentId, lines, around);

  @override
  Future<Result<BookingOutcome>> submit(BookingSubmission submission) =>
      _answer;

  @override
  Future<Result<MonthAvailability>> rescheduleMonth(
    String appointmentId,
    List<RescheduleMove> moves, {
    required int year,
    required int month,
  }) => _inner.rescheduleMonth(appointmentId, moves, year: year, month: month);

  @override
  Future<Result<List<DateTime>>> rescheduleSlots(
    String appointmentId,
    List<RescheduleMove> moves,
    SalonDate date,
  ) => _inner.rescheduleSlots(appointmentId, moves, date);

  @override
  Future<Result<BookingOutcome>> reschedule(RescheduleSubmission submission) =>
      _answer;
}
