import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/appointment_detail_view_model.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/waitlist_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_done_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/booking_view.dart';
import 'package:horelia_cliente/features/booking/ui/views/waitlist_view.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/flow_c_fixtures.dart';
import '../helpers/flow_d_fixtures.dart';
import '../helpers/flow_e_fixtures.dart';
import '../helpers/page_golden.dart';
import '../helpers/pump_app.dart';

class _Booking extends MockCubit<BookingState> implements BookingViewModel;

class _Waitlist extends MockCubit<WaitlistState> implements WaitlistViewModel;

class _Detail extends MockCubit<AppointmentDetailState>
    implements AppointmentDetailViewModel;

class _Permission extends MockCubit<PermissionState>
    implements PermissionViewModel;

C _showing<C extends MockCubit<Object?>>(C cubit, Object? state) {
  when(() => cubit.state).thenReturn(state);
  when(() => cubit.isClosed).thenReturn(false);
  return cubit;
}

Widget _booking(BookingState state) => BlocProvider<BookingViewModel>.value(
  value: _showing<_Booking>(_Booking(), state),
  child: const BookingContent(slug: 'studio-bela-flor'),
);

Widget _done(AppointmentDetailState state) =>
    BlocProvider<AppointmentDetailViewModel>.value(
      value: _showing<_Detail>(_Detail(), state),
      child: const BookingDoneContent(),
    );

Widget _waitlist(WaitlistState state) => BlocProvider<WaitlistViewModel>.value(
  value: _showing<_Waitlist>(_Waitlist(), state),
  child: const WaitlistContent(slug: 'studio-bela-flor'),
);

/// The pages of flow D (CLI-30 to CLI-37), compared side by side with
/// `node tools/design/render_v2.cjs V2-CLI-3` (spec 002, T040).
void main() {
  final booked = AppointmentDetailState.success(
    appointment: appointmentAt(november(13, 15)),
  );

  pageGolden(
    'cli_30_professional',
    description: 'CLI-30 Profissional: the second service, no preference',
    page: () => _booking(
      bookingReady(
        step: BookingStep.professional,
        draft: bookingDraft(first: ana),
        lineIndex: 1,
      ),
    ),
  );
  pageGolden(
    'cli_30_professional_chosen',
    description: 'CLI-30 Profissional 2: the first service, with Ana Paula',
    page: () => _booking(
      bookingReady(
        step: BookingStep.professional,
        draft: bookingDraft(first: ana),
      ),
    ),
  );
  pageGolden(
    'cli_31_schedule',
    description: 'CLI-31 Data e horário',
    page: () => _booking(scheduleOnFriday),
  );
  pageGolden(
    'cli_31_schedule_android_gesture',
    description: 'CLI-31 on Android with the gesture bar',
    insets: androidGestureInsets,
    page: () => _booking(scheduleOnFriday),
  );
  pageGolden(
    'cli_32_day_full',
    description: 'CLI-32 Dia sem horários',
    page: () => _booking(scheduleOnFullDay),
  );
  pageGolden(
    'cli_33_review_limit',
    description: 'spec 005 CLI-33 the limit of the place',
    page: () => _booking(
      reviewOfFriday.copyWith(
        failure: const ConflictFailure(
          code: ConflictCodes.bookingLimitReached,
          cause: BookingLimit(3),
        ),
      ),
    ),
  );
  pageGolden(
    'cli_30_professional_left',
    description: 'spec 005 CLI-30 the professional left, choose again',
    page: () => _booking(
      bookingReady(step: BookingStep.professional)
          .copyWith(notice: BookingNotice.professionalLeft),
    ),
  );
  pageGolden(
    'cli_33_review',
    description: 'CLI-33 Revisão',
    page: () => _booking(reviewOfFriday),
  );
  pageGolden(
    'cli_33_review_android',
    description: 'CLI-33 on Android above the system bar',
    insets: androidInsets,
    page: () => _booking(reviewOfFriday),
  );
  pageGolden(
    'cli_35_booked',
    description: 'CLI-35 Horário marcado',
    page: () => _done(booked),
  );
  // "Agendar com" a professional, with no service yet: no board, compared
  // with CLI-30 and CLI-31 (T051).
  pageGolden(
    'booking_pick_service',
    description: '"Qual serviço?" after "Agendar com" Ana Paula',
    page: () => _booking(
      BookingPickService(
        place: belaFlor,
        professional: ana,
        services: const [escova, progressiva],
      ),
    ),
  );
  // A new account that skipped the permission screens is offered
  // notifications under the booking: no board, compared with CLI-35 (T051).
  pageGolden(
    'cli_35_booked_notifications',
    description: 'CLI-35 with the notifications card',
    // Scrolled to the card, under the booking.
    before: (tester) async {
      await tester.scrollUntilVisible(
        find.text(l10n.notificationsTitle),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
    },
    page: () => MultiBlocProvider(
      providers: [
        BlocProvider<AppointmentDetailViewModel>.value(
          value: _showing<_Detail>(_Detail(), booked),
        ),
        BlocProvider<PermissionViewModel>.value(
          value: _showing<_Permission>(
            _Permission(),
            const PermissionState.initial(),
          ),
        ),
      ],
      child: const BookingDoneContent(asksNotifications: true),
    ),
  );
  pageGolden(
    'cli_35_booked_android',
    description: 'CLI-35 on Android above the system bar',
    insets: androidInsets,
    page: () => _done(booked),
  );
  pageGolden(
    'cli_36_waitlist',
    description: 'CLI-36 Lista de espera',
    page: () => _waitlist(waitlistOfSaturday),
  );
  pageGolden(
    'cli_36_waitlist_android',
    description: 'CLI-36 on Android above the system bar',
    insets: androidInsets,
    page: () => _waitlist(waitlistOfSaturday),
  );
  // While they load, the shape of what is coming (DS-01; no board).
  pageGolden(
    'cli_35_booked_loading',
    description: 'CLI-35 while the appointment loads',
    page: () => _done(const AppointmentDetailState.loading()),
  );
  pageGolden(
    'cli_36_waitlist_loading',
    description: 'CLI-36 while the booking loads',
    page: () => _waitlist(const WaitlistState.loading()),
  );
  pageGolden(
    'cli_37_unavailable',
    description: 'CLI-37 Horário indisponível',
    page: () => _booking(fridayTaken),
  );
}
