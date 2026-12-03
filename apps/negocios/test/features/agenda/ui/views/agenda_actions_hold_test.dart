import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/salon_appointment_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/agenda_actions.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_appointment.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/agenda_fixtures.dart';
import '../../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonAgendaRepository;

/// Rule 13 on the actions of NGW-03 and NGW-04 (T142): while an action is on
/// its way, back, dragging the sheet down and the controls that change the
/// request are off, and a refusal because someone else of the salon acted
/// first stays on the panel with what she typed.
void main() {
  late _MockRepository repository;

  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
    registerFallbackValue(DateTime.utc(2026));
    registerFallbackValue(CloseOutcome.completed);
  });

  Future<void> withRepository({
    DateTime? now,
    Map<String, Object?> actions = const {
      'can_cancel': true,
      'can_complete': false,
      'can_mark_no_show': false,
      'can_correct': false,
    },
  }) async {
    await setUpApp(now: now);
    repository = _MockRepository();
    when(
      () => repository.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) async => Success(agendaOf()));
    when(
      () => repository.watchChanges(
        any(),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    ).thenAnswer((_) => const Stream.empty());
    when(() => repository.appointment(apptId)).thenAnswer(
      (_) async => Success(
        SalonAppointmentMapper.fromJson(appointmentJson(actions: actions))!,
      ),
    );
    getIt
      ..unregister<SalonAgendaRepository>()
      ..registerSingleton<SalonAgendaRepository>(repository);
  }

  /// The agenda pushed over a first page, so that back has somewhere to go.
  Future<void> openAgenda(
    WidgetTester tester, {
    String? openAppointmentId,
    String? staffMemberId,
  }) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AgendaPage(
                  establishmentId: salonId,
                  date: const SalonDate(2026, 11, 27),
                  openAppointmentId: openAppointmentId,
                  staffMemberId: staffMemberId,
                ),
              ),
            ),
            child: const Text('home'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('home'));
    await tester.settle();
  }

  /// System back and, on a phone, dragging the sheet down by [title].
  Future<void> tryToLeave(WidgetTester tester, String title) async {
    await tester.binding.handlePopRoute();
    await tester.settle();
    if (tester.view.physicalSize == phoneScreen) {
      await tester.drag(find.text(title).first, const Offset(0, 600));
      await tester.settle();
    }
  }

  Finder button(String label) => find.widgetWithText(HButton, label);
  bool off(WidgetTester tester, String label) =>
      tester.widget<HButton>(button(label)).onPressed == null;

  testWidgets('on a phone, with nothing on its way, dragging the sheet down '
      'still closes it', (tester) async {
    await withRepository();
    useScreen(tester, phoneScreen);
    await openAgenda(tester, staffMemberId: ana);
    await tester.tap(button(l10n.blockTimeButton).first);
    await tester.settle();
    await tester.drag(find.text(l10n.blockMessage), const Offset(0, 600));
    await tester.settle();
    expect(find.text(l10n.blockMessage), findsNothing);
  });

  for (final screen in [phoneScreen, wideScreen]) {
    final name = screen == phoneScreen ? 'on a phone' : 'wide';

    group(name, () {
      testWidgets('cancelling by the salon holds back, the reason and '
          '"Manter"; a refusal because someone acted first keeps the '
          'reason', (tester) async {
        await withRepository();
        final answer = Completer<Result<void>>();
        when(() => repository.cancelBySalon(apptId, any()))
            .thenAnswer((_) => answer.future);
        useScreen(tester, screen);
        await openAgenda(tester, openAppointmentId: apptId);
        await tester.tap(find.text(l10n.detailCancel));
        await tester.settle();
        await tester.enterText(find.byType(TextField), 'Ana Paula saiu cedo');
        await tester.tap(button(l10n.cancelConfirm));
        await tester.pump();

        await tryToLeave(tester, l10n.cancelNotice);

        expect(find.text(l10n.cancelNotice), findsOneWidget);
        expect(find.text('home'), findsNothing);
        expect(off(tester, l10n.cancelConfirm), isTrue);
        expect(off(tester, l10n.cancelKeep), isTrue);
        expect(
          tester.widget<TextField>(find.byType(TextField)).enabled,
          isFalse,
        );

        answer.complete(
          const Failure(
            ConflictFailure(code: SalonConflictCodes.invalidAppointmentStatus),
          ),
        );
        await tester.settle();
        expect(find.text(l10n.cancelAlreadyStarted), findsOneWidget);
        expect(find.text('Ana Paula saiu cedo'), findsOneWidget);
        expect(off(tester, l10n.cancelKeep), isFalse);
        verify(() => repository.cancelBySalon(apptId, any())).called(1);
      });

      testWidgets('cancelling in a salon closed meanwhile says so and '
          'keeps the reason (T148)', (tester) async {
        await withRepository();
        when(() => repository.cancelBySalon(apptId, any())).thenAnswer(
          (_) async => const Failure(
            ConflictFailure(code: NegociosConflictCodes.establishmentClosed),
          ),
        );
        useScreen(tester, screen);
        await openAgenda(tester, openAppointmentId: apptId);
        await tester.tap(find.text(l10n.detailCancel));
        await tester.settle();
        await tester.enterText(find.byType(TextField), 'Ana Paula saiu cedo');
        await tester.tap(button(l10n.cancelConfirm));
        await tester.settle();
        expect(find.text(l10n.establishmentClosedAction), findsOneWidget);
        expect(find.text('Ana Paula saiu cedo'), findsOneWidget);
        expect(off(tester, l10n.cancelKeep), isFalse);
      });

      group('refused with invalid_appointment_status, the panel reads the '
          'appointment again (T142)', () {
        const refused = Failure<void>(
          ConflictFailure(code: SalonConflictCodes.invalidAppointmentStatus),
        );

        /// Opens the cancel sheet, types the reason and sends it; the
        /// appointment then reads as [after] (null: the reading fails).
        Future<void> refuse(
          WidgetTester tester, {
          required Result<SalonAppointment> after,
        }) async {
          await withRepository();
          when(() => repository.cancelBySalon(apptId, any()))
              .thenAnswer((_) async => refused);
          useScreen(tester, screen);
          await openAgenda(tester, openAppointmentId: apptId);
          await tester.tap(find.text(l10n.detailCancel));
          await tester.settle();
          await tester.enterText(find.byType(TextField), 'Ana Paula saiu cedo');
          clearInteractions(repository);
          when(() => repository.appointment(apptId))
              .thenAnswer((_) async => after);
          await tester.tap(button(l10n.cancelConfirm));
          await tester.settle();
          verify(() => repository.cancelBySalon(apptId, any())).called(1);
        }

        int agendaReadsSinceSend() => verify(
          () => repository.agenda(
            establishmentId: any(named: 'establishmentId'),
            from: any(named: 'from'),
            view: any(named: 'view'),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        ).callCount;

        // Whoever acted first, the panel goes back to the fresh detail with
        // why (T150); never the "already started" of the sheet.
        for (final (status, text, label)
            in <(String, String Function(), String Function())>[
              (
                'cancelled_by_establishment',
                () => l10n.cancelAlreadyCancelledBySalon,
                () => l10n.statusCancelledByEstablishment,
              ),
              (
                'cancelled_by_client',
                () => l10n.cancelAlreadyCancelledByClient,
                () => l10n.statusCancelledByClient,
              ),
              (
                'completed',
                () => l10n.cancelAlreadyCompleted,
                () => l10n.statusCompleted,
              ),
              (
                'no_show',
                () => l10n.cancelAlreadyNoShow,
                () => l10n.statusNoShow,
              ),
            ]) {
          testWidgets('$status first by someone else: back on the detail, '
              'with why; the agenda is read again', (tester) async {
            await refuse(
              tester,
              after: Success(
                SalonAppointmentMapper.fromJson(
                  appointmentJson(status: status, actions: const {}),
                )!,
              ),
            );
            expect(find.text(text()), findsOneWidget);
            expect(find.text(l10n.cancelAlreadyStarted), findsNothing);
            expect(find.text(l10n.cancelNotice), findsNothing);
            expect(find.text(label()), findsWidgets);
            expect(find.text(l10n.detailCancel), findsNothing);
            expect(agendaReadsSinceSend(), 1);
          });
        }

        testWidgets('started meanwhile: "already started" on the sheet with '
            'the reason; the detail behind is the fresh one', (tester) async {
          await refuse(
            tester,
            after: Success(
              SalonAppointmentMapper.fromJson(
                appointmentJson(
                  actions: const {
                    'can_cancel': false,
                    'can_complete': true,
                    'can_mark_no_show': true,
                    'can_correct': false,
                  },
                ),
              )!,
            ),
          );
          expect(find.text(l10n.cancelAlreadyStarted), findsOneWidget);
          expect(find.text(l10n.cancelAlreadyCancelledBySalon), findsNothing);
          expect(find.text('Ana Paula saiu cedo'), findsOneWidget);
          expect(agendaReadsSinceSend(), 1);

          await tester.tap(button(l10n.cancelKeep));
          await tester.settle();
          expect(find.text(l10n.detailComplete), findsOneWidget);
          expect(find.text(l10n.detailCancel), findsNothing);
        });

        testWidgets('the reading fails: "already started", as before, with '
            'the reason', (tester) async {
          await refuse(tester, after: const Failure(NetworkFailure()));
          expect(find.text(l10n.cancelAlreadyStarted), findsOneWidget);
          expect(find.text(l10n.cancelAlreadyCancelledBySalon), findsNothing);
          expect(find.text('Ana Paula saiu cedo'), findsOneWidget);
          expect(off(tester, l10n.cancelConfirm), isFalse);
          verifyNever(
            () => repository.agenda(
              establishmentId: any(named: 'establishmentId'),
              from: any(named: 'from'),
              view: any(named: 'view'),
              staffMemberId: any(named: 'staffMemberId'),
            ),
          );
        });
      });

      for (final (outcome, open, title, confirm, code) in [
        (
          CloseOutcome.completed,
          l10n.detailComplete,
          l10n.completeTitle,
          l10n.completeConfirm,
          SalonConflictCodes.invalidStatusTransition,
        ),
        (
          CloseOutcome.noShow,
          l10n.detailNoShow,
          l10n.noShowTitle,
          l10n.noShowConfirm,
          SalonConflictCodes.invalidAppointmentStatus,
        ),
      ]) {
        testWidgets('"$confirm" holds back and "Voltar"; "$code" because '
            'someone acted first stays on the panel with why', (tester) async {
          await withRepository(
            actions: const {
              'can_cancel': false,
              'can_complete': true,
              'can_mark_no_show': true,
              'can_correct': false,
            },
          );
          final answer = Completer<Result<void>>();
          when(() => repository.close(apptId, outcome))
              .thenAnswer((_) => answer.future);
          useScreen(tester, screen);
          await openAgenda(tester, openAppointmentId: apptId);
          await tester.tap(find.text(open));
          await tester.settle();
          await tester.tap(button(confirm));
          await tester.pump();

          await tryToLeave(tester, title);

          expect(find.text(title), findsOneWidget);
          expect(find.text('home'), findsNothing);
          expect(off(tester, confirm), isTrue);
          expect(off(tester, l10n.back), isTrue);

          answer.complete(Failure(ConflictFailure(code: code)));
          await tester.settle();
          expect(find.text(title), findsOneWidget);
          expect(find.text(l10n.closeInvalid), findsOneWidget);
          expect(off(tester, l10n.back), isFalse);
          verify(() => repository.close(apptId, outcome)).called(1);
        });
      }

      testWidgets('blocking holds back and every field of the form', (
        tester,
      ) async {
        await withRepository();
        final answer = Completer<Result<BlockOutcome>>();
        when(
          () => repository.blockTime(
            establishmentId: any(named: 'establishmentId'),
            staffMemberId: any(named: 'staffMemberId'),
            startsAt: any(named: 'startsAt'),
            endsAt: any(named: 'endsAt'),
            note: any(named: 'note'),
          ),
        ).thenAnswer((_) => answer.future);
        useScreen(tester, screen);
        await openAgenda(tester, staffMemberId: ana);
        await tester.tap(button(l10n.blockTimeButton).first);
        await tester.settle();
        await tester.tap(button(l10n.blockSubmit));
        await tester.pump();

        await tryToLeave(tester, l10n.blockMessage);

        expect(find.text(l10n.blockMessage), findsOneWidget);
        expect(find.text('home'), findsNothing);
        expect(off(tester, l10n.blockSubmit), isTrue);
        for (final round in tester.widgetList<HRoundButton>(
          find.descendant(
            of: find.byType(HSidePanel),
            matching: find.byType(HRoundButton),
          ),
        )) {
          expect(round.onPressed, isNull);
        }
        expect(
          tester.widget<TextField>(find.byType(TextField)).enabled,
          isFalse,
        );

        answer.complete(const Failure(NetworkFailure()));
        await tester.settle();
        expect(find.text(l10n.blockMessage), findsOneWidget);
        expect(off(tester, l10n.blockSubmit), isFalse);
      });

      testWidgets('releasing a block holds back and the button', (
        tester,
      ) async {
        await withRepository();
        final answer = Completer<Result<void>>();
        when(() => repository.releaseBlock(any()))
            .thenAnswer((_) => answer.future);
        useScreen(tester, screen);
        await openAgenda(tester, staffMemberId: ana);
        await tester.ensureVisible(find.text(l10n.entryBlocked).first);
        await tester.tap(find.text(l10n.entryBlocked).first);
        await tester.settle();
        await tester.tap(find.text(l10n.blockRelease));
        await tester.pump();

        await tryToLeave(tester, l10n.blockDetailTitle);

        expect(find.text(l10n.blockDetailTitle), findsWidgets);
        expect(find.text('home'), findsNothing);
        expect(
          tester
              .widget<HButton>(
                find.ancestor(
                  of: find.text(l10n.blockRelease),
                  matching: find.byType(HButton),
                ),
              )
              .onPressed,
          isNull,
        );

        answer.complete(const Success(null));
        await tester.settle();
        expect(find.text(l10n.blockRelease), findsNothing);
      });

      // A link to an appointment already cancelled or closed opens it with
      // its status and no action: the server sends no `actions` (T149).
      for (final (status, label) in <(String, String Function())>[
        ('cancelled_by_client', () => l10n.statusCancelledByClient),
        (
          'cancelled_by_establishment',
          () => l10n.statusCancelledByEstablishment,
        ),
        ('completed', () => l10n.statusCompleted),
        ('no_show', () => l10n.statusNoShow),
      ]) {
        testWidgets('a link to one $status opens it with no action (T149)', (
          tester,
        ) async {
          await withRepository();
          when(() => repository.appointment(apptId)).thenAnswer(
            (_) async => Success(
              SalonAppointmentMapper.fromJson(
                appointmentJson(status: status, actions: const {}),
              )!,
            ),
          );
          useScreen(tester, screen);
          await openAgenda(tester, openAppointmentId: apptId);

          expect(find.text(label()), findsWidgets);
          for (final action in [
            l10n.detailCancel,
            l10n.detailComplete,
            l10n.detailNoShow,
            l10n.detailCorrectNoShow,
            l10n.detailCorrectCompleted,
          ]) {
            expect(find.text(action), findsNothing);
          }
          verifyNever(() => repository.cancelBySalon(any(), any()));
        });
      }

      // The form has no link of its own: it opens over the agenda, and its
      // way out without sending is "Fechar" (T149, rule 15).
      testWidgets('the block form closes by "Fechar" without sending, and '
          'the agenda stays (T149)', (tester) async {
        await withRepository();
        useScreen(tester, screen);
        await openAgenda(tester, staffMemberId: ana);
        await tester.tap(button(l10n.blockTimeButton).first);
        await tester.settle();
        expect(find.text(l10n.blockMessage), findsOneWidget);

        await tester.tap(find.bySemanticsLabel(l10n.detailClose));
        await tester.settle();

        expect(find.text(l10n.blockMessage), findsNothing);
        expect(find.text('home'), findsNothing);
        expect(button(l10n.blockTimeButton), findsWidgets);
        verifyNever(
          () => repository.blockTime(
            establishmentId: any(named: 'establishmentId'),
            staffMemberId: any(named: 'staffMemberId'),
            startsAt: any(named: 'startsAt'),
            endsAt: any(named: 'endsAt'),
            note: any(named: 'note'),
          ),
        );
      });

      // At 23:50 of Friday in the salon (Saturday in UTC) no quarter is left
      // today: the form opens on Saturday at 09:00 and says "Amanhã" (T149).
      testWidgets('after 23:45 of the salon the block form opens tomorrow, '
          'and says so (T149)', (tester) async {
        await withRepository(now: DateTime.utc(2026, 11, 28, 2, 50));
        when(
          () => repository.blockTime(
            establishmentId: any(named: 'establishmentId'),
            staffMemberId: any(named: 'staffMemberId'),
            startsAt: any(named: 'startsAt'),
            endsAt: any(named: 'endsAt'),
            note: any(named: 'note'),
          ),
        ).thenAnswer((_) async => const Success(BlockCreated('b1')));
        useScreen(tester, screen);
        await openAgenda(tester, staffMemberId: ana);
        await tester.tap(button(l10n.blockTimeButton).first);
        await tester.settle();

        final saturday = formatLongDay(l10n, const SalonDate(2026, 11, 28));
        expect(
          find.text(l10n.blockDayTomorrow(saturday.toLowerCase())),
          findsOneWidget,
        );
        expect(find.text('09:00'), findsWidgets);

        await tester.tap(
          find.descendant(
            of: find.byType(HSidePanel),
            matching: find.bySemanticsLabel(l10n.previousDay),
          ),
        );
        await tester.settle();
        expect(
          find.descendant(
            of: find.byType(HSidePanel),
            matching: find.text(
              formatLongDay(l10n, const SalonDate(2026, 11, 27)),
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(
          find.descendant(
            of: find.byType(HSidePanel),
            matching: find.bySemanticsLabel(l10n.nextDay),
          ),
        );
        await tester.settle();

        await tester.tap(button(l10n.blockSubmit));
        await tester.settle();
        verify(
          () => repository.blockTime(
            establishmentId: salonId,
            staffMemberId: ana,
            startsAt: DateTime.utc(2026, 11, 28, 12),
            endsAt: DateTime.utc(2026, 11, 28, 13),
          ),
        ).called(1);
      });

      testWidgets('releasing a block that is no longer there closes the '
          'panel, reads the agenda again and says so (T149)', (tester) async {
        await withRepository();
        when(() => repository.releaseBlock(any()))
            .thenAnswer((_) async => const Failure(NotFoundFailure()));
        useScreen(tester, screen);
        await openAgenda(tester, staffMemberId: ana);
        await tester.ensureVisible(find.text(l10n.entryBlocked).first);
        await tester.tap(find.text(l10n.entryBlocked).first);
        await tester.settle();
        final readsBefore = verify(
          () => repository.agenda(
            establishmentId: any(named: 'establishmentId'),
            from: any(named: 'from'),
            view: any(named: 'view'),
            staffMemberId: any(named: 'staffMemberId'),
          ),
        ).callCount;
        await tester.tap(find.text(l10n.blockRelease));
        await tester.pump();
        await tester.pump();

        expect(find.text(l10n.blockGone), findsOneWidget);
        await tester.settle();
        expect(find.text(l10n.blockRelease), findsNothing);
        expect(find.text(l10n.blockDetailTitle), findsNothing);
        expect(find.text('home'), findsNothing);
        verify(() => repository.releaseBlock(any())).called(1);
        expect(
          verify(
            () => repository.agenda(
              establishmentId: any(named: 'establishmentId'),
              from: any(named: 'from'),
              view: any(named: 'view'),
              staffMemberId: any(named: 'staffMemberId'),
            ),
          ).callCount,
          1,
        );
        expect(readsBefore, greaterThan(0));
      });
    });
  }
}
