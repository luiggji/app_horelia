import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/shell/app_tab.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/day_availability.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/upcoming_appointments.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointments_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/cancel_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reminder_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/reschedule_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointment_detail_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/appointments_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/cancel_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reminder_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/reschedule_view.dart';
import 'package:horelia_cliente/features/appointments/ui/views/review_view.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_preferences.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_highlight.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';
import '../helpers/pump_app.dart';
import '../helpers/review_fixtures.dart';

class _Appointments extends MockCubit<AppointmentsState>
    implements AppointmentsViewModel;

class _Detail extends MockCubit<AppointmentDetailState>
    implements AppointmentDetailViewModel;

class _Cancel extends MockCubit<CancelState> implements CancelViewModel;

class _Reminder extends MockCubit<ReminderState> implements ReminderViewModel;

class _Reschedule extends MockCubit<RescheduleState>
    implements RescheduleViewModel;

class _Review extends MockCubit<ReviewState> implements ReviewViewModel;

/// 10:00 of Wednesday, 11/11/2026, in Santo Antônio da Platina: the "today"
/// of the V2 screens, so the dates of the demonstration match them.
final Clock _clock = FixedClock(DateTime.utc(2026, 11, 11, 13));

const String _reviewText =
    'A Bianca foi caprichosa e o esmalte durou três semanas sem lascar.';

C _showing<C extends MockCubit<Object?>>(C cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}

Widget _provide<C extends Cubit<Object?>>(Object cubit, Widget child) =>
    BlocProvider<C>.value(value: cubit as C, child: child);

/// [child] above the bottom bar, as the Agendamentos tab.
Widget _tab(Widget child) => Scaffold(
  body: child,
  bottomNavigationBar: HBottomNavBar(
    items: [
      for (final item in AppTab.values)
        HNavItem(icon: item.icon, label: item.label(l10n)),
    ],
    currentIndex: AppTab.appointments.index,
    onSelected: (_) {},
  ),
);

/// [sheet] at the bottom of a darkened screen, as a sheet route shows it
/// over the appointment: with a screen below, so without the "Fechar" of a
/// sheet opened alone by a link (flow rule 15).
Widget _sheet(Widget sheet) => Navigator(
  pages: [
    const MaterialPage<void>(child: SizedBox.shrink()),
    MaterialPage<void>(
      child: Scaffold(
        backgroundColor: HoreliaColors.light.scrim,
        body: Align(alignment: Alignment.bottomCenter, child: sheet),
      ),
    ),
  ],
  onDidRemovePage: (_) {},
);

T _value<T>(Result<T> result) => (result as Success<T>).value;

/// The pages of flow E (CLI-40 to CLI-46), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-4` (spec 002, T042).
void main() {
  late UpcomingAppointments upcoming;
  late List<Appointment> past;
  late Appointment blowDry;
  late Appointment next;
  late MonthAvailability november;
  late List<ZonedDateTime> slots;

  setUpAll(() async {
    final demo = DemoController(latency: Duration.zero, clock: _clock)
      ..session.value = DemoSession.signedIn;
    final repository = DemoAppointmentsRepository(demo);
    final all = _value(await repository.upcoming());
    // The V2 list has the two appointments of the screens; the one Início
    // shows as the next is used for the late cancelling.
    upcoming = all.copyWith(
      appointments: [
        for (final appointment in all.appointments)
          if (appointment.id != DemoAppointments.nextId) appointment,
      ],
    );
    past = _value(await repository.past());
    blowDry = _value(await repository.get(DemoAppointments.blowDryId));
    next = _value(await repository.get(DemoAppointments.nextId));
    november = _value(
      await repository.rescheduleDays(blowDry.id, year: 2026, month: 11),
    );
    slots = _value(
      await repository.rescheduleSlots(
        blowDry.id,
        ZonedDateTime.local(blowDry.start.zone, 2026, 11, 16),
      ),
    );
  });

  Widget list(AppointmentsState state) => _tab(
    _provide<AppointmentsViewModel>(
      _showing(_Appointments(), state),
      AppointmentsContent(
        tab: state.tab,
        onTabSelected: (_) {},
        loadOnOpen: false,
      ),
    ),
  );

  Widget detail(Appointment appointment) =>
      _provide<AppointmentDetailViewModel>(
        _showing(
          _Detail(),
          AppointmentDetailState.success(appointment: appointment),
        ),
        const AppointmentDetailContent(),
      );

  group('flow E pages', () {
    pageGolden(
      'cli_40_appointments',
      // Also on small and large Android phones, with 1.3× text.
      devices: true,
      page: () => list(
        AppointmentsState.success(
          tab: AppointmentsTab.upcoming,
          upcoming: upcoming,
        ),
      ),
    );

    pageGolden(
      'cli_40_appointments_past',
      page: () => list(
        AppointmentsState.success(tab: AppointmentsTab.past, past: past),
      ),
    );

    pageGolden('cli_41_appointment', page: () => detail(blowDry));

    // Spec 005: how the past ends on the real agenda (DS-06 tags).
    pageGolden(
      'cli_40_appointments_past_endings',
      description:
          'spec 005 CLI-40 Anteriores: no-show, cancelled by the place',
      page: () => list(
        AppointmentsState.success(
          tab: AppointmentsTab.past,
          past: [
            // None of them can be reviewed, as the database says.
            past.first.copyWith(
              status: AppointmentStatus.awaitingClose,
              canReview: false,
            ),
            past.first.copyWith(
              id: 'no-show',
              status: AppointmentStatus.noShow,
              canReview: false,
            ),
            past.first.copyWith(
              id: 'by-place',
              status: AppointmentStatus.cancelledByEstablishment,
              canReview: false,
            ),
          ],
        ),
      ),
    );

    pageGolden(
      'cli_41_appointment_cancelled_by_place',
      description: 'spec 005 CLI-41 cancelled by the place',
      page: () => detail(
        blowDry.copyWith(status: AppointmentStatus.cancelledByEstablishment),
      ),
    );

    pageGolden(
      'cli_41_appointment_attendance_confirmed',
      page: () => detail(
        blowDry.copyWith(status: AppointmentStatus.attendanceConfirmed),
      ),
    );

    pageGolden(
      'cli_42_cancel',
      page: () => _sheet(
        _provide<CancelViewModel>(
          _showing(
            _Cancel(),
            CancelState.success(
              appointment: blowDry,
              late: false,
              reason: CancelReason.unforeseen,
            ),
          ),
          CancelContent(id: blowDry.id, clock: _clock),
        ),
      ),
    );

    pageGolden(
      'cli_42_cancel_late',
      page: () => _sheet(
        _provide<CancelViewModel>(
          _showing(
            _Cancel(),
            CancelState.success(appointment: next, late: true),
          ),
          CancelContent(id: next.id, clock: _clock),
        ),
      ),
    );

    // After a reschedule after the notice, inside the notice again: only
    // cancelling is left (decision of 23/11/2026; no board).
    pageGolden(
      'cli_42_cancel_late_rescheduled',
      page: () => _sheet(
        _provide<CancelViewModel>(
          _showing(
            _Cancel(),
            CancelState.success(
              appointment: next.copyWith(lateRescheduleAvailable: false),
              late: true,
              canReschedule: false,
            ),
          ),
          CancelContent(id: next.id, clock: _clock),
        ),
      ),
    );

    // The one reschedule after the notice warns first (no board).
    pageGolden(
      'cli_43_reschedule_late',
      page: () => _provide<RescheduleViewModel>(
        _showing(
          _Reschedule(),
          RescheduleState.success(
            appointment: next,
            month: november,
            late: true,
          ),
        ),
        RescheduleContent(id: next.id),
      ),
    );

    pageGolden(
      'cli_43_reschedule',
      page: () => _provide<RescheduleViewModel>(
        _showing(
          _Reschedule(),
          RescheduleState.success(
            appointment: blowDry,
            month: november,
            day: ZonedDateTime.local(blowDry.start.zone, 2026, 11, 16),
            slots: slots,
            slot: slots[1],
          ),
        ),
        RescheduleContent(id: blowDry.id),
      ),
    );

    // CLI-44 by the boards of spec 007 (V2-CLI-44-*-007).
    for (final (name, state) in [
      (
        'cli_44_review',
        ReviewState.success(
          context: canReview,
          draft: emptyDraft.copyWith(
            rating: 5,
            highlights: {ReviewHighlight.service, ReviewHighlight.result},
          ),
        ),
      ),
      (
        'cli_44_review_sending',
        ReviewState.success(
          context: canReview,
          draft: emptyDraft.copyWith(
            rating: 5,
            highlights: {ReviewHighlight.service, ReviewHighlight.result},
            body: _reviewText,
          ),
          submitting: true,
        ),
      ),
      (
        'cli_44_review_error',
        ReviewState.success(
          context: canReview,
          draft: emptyDraft.copyWith(
            rating: 5,
            highlights: {ReviewHighlight.service, ReviewHighlight.result},
            body: _reviewText,
          ),
          failure: const ServerFailure(),
        ),
      ),
      (
        'cli_44_review_reviewed',
        ReviewState.reviewed(context: reviewed, review: myReview),
      ),
      (
        'cli_44_review_not_yet',
        const ReviewState.unavailable(reason: ReviewUnavailableReason.notYet),
      ),
      (
        'cli_44_review_window_closed',
        const ReviewState.unavailable(
          reason: ReviewUnavailableReason.windowClosed,
        ),
      ),
      (
        'cli_44_review_not_found',
        const ReviewState.unavailable(reason: ReviewUnavailableReason.notFound),
      ),
    ]) {
      pageGolden(
        name,
        page: () => _provide<ReviewViewModel>(
          _showing(_Review(), state),
          ReviewContent(key: ValueKey(name)),
        ),
      );
    }

    // While they load, the shape of what is coming (DS-01; no board).
    pageGolden(
      'cli_42_cancel_loading',
      page: () => _sheet(
        _provide<CancelViewModel>(
          _showing(_Cancel(), const CancelState.loading()),
          CancelContent(id: blowDry.id, clock: _clock),
        ),
      ),
    );

    pageGolden(
      'cli_44_review_loading',
      page: () => _provide<ReviewViewModel>(
        _showing(_Review(), const ReviewState.loading()),
        const ReviewContent(),
      ),
    );

    pageGolden(
      'cli_46_reminder_loading',
      page: () => _sheet(
        _provide<ReminderViewModel>(
          _showing(_Reminder(), const ReminderState.loading()),
          ReminderContent(id: blowDry.id),
        ),
      ),
    );

    pageGolden(
      'cli_45_appointments_empty',
      page: () =>
          list(const AppointmentsState.empty(tab: AppointmentsTab.upcoming)),
    );

    pageGolden(
      'cli_46_reminder',
      page: () => _sheet(
        _provide<ReminderViewModel>(
          _showing(
            _Reminder(),
            ReminderState.success(
              appointment: blowDry,
              lead: ReminderLead.hours24,
            ),
          ),
          ReminderContent(id: blowDry.id),
        ),
      ),
    );
  });

  // The same screens on Android phones, for what sits at the bottom: the
  // two actions of the appointment, the sheet and the summary with its
  // button. None of them touches the edge of the screen.
  group('flow E pages on Android', () {
    pageGolden(
      'cli_41_appointment_android',
      insets: androidInsets,
      page: () => detail(blowDry),
    );

    pageGolden(
      'cli_42_cancel_android',
      insets: androidInsets,
      page: () => _sheet(
        _provide<CancelViewModel>(
          _showing(
            _Cancel(),
            CancelState.success(appointment: blowDry, late: false),
          ),
          CancelContent(id: blowDry.id, clock: _clock),
        ),
      ),
    );

    pageGolden(
      'cli_43_reschedule_android_gesture',
      insets: androidGestureInsets,
      page: () => _provide<RescheduleViewModel>(
        _showing(
          _Reschedule(),
          RescheduleState.success(
            appointment: blowDry,
            month: november,
            day: ZonedDateTime.local(blowDry.start.zone, 2026, 11, 16),
            slots: slots,
            slot: slots[1],
          ),
        ),
        RescheduleContent(id: blowDry.id),
      ),
    );
  });
}
