import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/negocios_top_bar.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/client_picker_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/client_step.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/review_step.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/services_step.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/time_step.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-20 to NGW-23, "Marcar" (`/e/:establishmentId/book`), inside the shell
/// of the salon. Opened alone by its address it has its way out: the arrow
/// goes back a step, and from the first step to the agenda (rule 15).
class SalonBookingPage extends StatelessWidget {
  const SalonBookingPage({
    required this.establishmentId,
    this.clientId,
    this.date,
    this.staffMemberId,
    super.key,
  });

  final String establishmentId;
  final String? clientId;
  final SalonDate? date;
  final String? staffMemberId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) {
          final viewModel = getIt<SalonBookingViewModel>(
            param1: establishmentId,
          );
          unawaited(
            viewModel.open(
              clientId: clientId,
              date: date,
              staffMemberId: staffMemberId,
            ),
          );
          return viewModel;
        },
      ),
      BlocProvider(
        create: (_) {
          final viewModel = getIt<ClientPickerViewModel>(
            param1: establishmentId,
          );
          unawaited(viewModel.open());
          return viewModel;
        },
      ),
    ],
    child: _BookingScreen(establishmentId: establishmentId),
  );
}

class _BookingScreen extends StatelessWidget {
  const _BookingScreen({required this.establishmentId});

  final String establishmentId;

  void _toAgenda(BuildContext context) =>
      AgendaRoute(establishmentId: establishmentId).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SalonBookingViewModel, SalonBookingState>(
      listenWhen: (_, now) => now is SalonBookingDone,
      listener: (context, state) {
        final appointment = (state as SalonBookingDone).appointment;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.transparent,
            elevation: 0,
            padding: EdgeInsets.zero,
            content: HToastBar(
              message: l10n.bookDone(appointment.client.name ?? ''),
            ),
          ),
        );
        AppointmentRoute(
          establishmentId: establishmentId,
          appointmentId: appointment.id,
        ).go(context);
      },
      builder: (context, state) {
        final flow = switch (state) {
          SalonBookingReady(:final flow) => flow,
          _ => null,
        };
        final submitting = flow?.submitting ?? false;
        final Widget body = switch (state) {
          SalonBookingLoading() ||
          SalonBookingDone() => HLoadingView(message: l10n.bookTitle),
          SalonBookingFailure(:final failure) => _Centered(
            child: () {
              final message = failureMessage(l10n, failure);
              return HStateView(
                icon: message.icon,
                title: message.title,
                message: message.message,
                actionLabel: l10n.retry,
                onAction: () => context.read<SalonBookingViewModel>().open(),
                secondaryLabel: l10n.bookBackToAgenda,
                onSecondary: () => _toAgenda(context),
              );
            }(),
          ),
          SalonBookingInvalid(:final reason) => _Centered(
            child: HStateView(
              icon: HoreliaIcons.search,
              title: reason == BookingInvalidReason.client
                  ? l10n.bookInvalidClientTitle
                  : l10n.bookInvalidStaffTitle,
              message: l10n.bookInvalidMessage,
              actionLabel: l10n.bookBackToAgenda,
              onAction: () => _toAgenda(context),
            ),
          ),
          SalonBookingEmpty() => _Centered(
            child: HStateView(
              icon: HoreliaIcons.list,
              title: l10n.bookEmptyTitle,
              message: l10n.bookEmptyMessage,
              actionLabel: l10n.bookBackToAgenda,
              onAction: () => _toAgenda(context),
            ),
          ),
          SalonBookingReady(:final flow) => _Flow(
            flow: flow,
            onLeave: () => _toAgenda(context),
          ),
        };
        return PopScope(
          // While it sends, going back waits (rule 13).
          canPop: !submitting,
          child: SalonShell(
            establishmentId: establishmentId,
            section: NegociosSection.agenda,
            locked: submitting,
            child: Stack(
              children: [
                Positioned.fill(child: body),
                if (flow?.confirmation
                    case final BookingNeedsConfirmation asked)
                  _OutsideHours(asked: asked, flow: flow!),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Centered extends StatelessWidget {
  const _Centered({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: child,
      ),
    ),
  );
}

class _Flow extends StatelessWidget {
  const _Flow({required this.flow, required this.onLeave});

  final BookingFlow flow;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 960;
        final step = switch (flow.step) {
          BookingStep.client => ClientStep(flow: flow),
          BookingStep.services => ServicesStep(flow: flow, wide: wide),
          BookingStep.time => TimeStep(flow: flow, wide: wide),
          BookingStep.review => ReviewStep(flow: flow),
        };
        final side = BookingSide(flow: flow);
        final header = Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s8,
              children: [
                HIconButton(
                  icon: HoreliaIcons.back,
                  label: flow.step == BookingStep.client
                      ? l10n.bookBackToAgenda
                      : l10n.bookBack,
                  onPressed: flow.submitting
                      ? null
                      : () {
                          if (!viewModel.back()) onLeave();
                        },
                ),
                Flexible(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.bookTitle,
                      style: HoreliaTextStyles.titleMd.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            BookingSteps(
              current: flow.step,
              compact: !wide,
              canOpen: flow.canOpen,
              onOpen: flow.submitting ? null : viewModel.goTo,
            ),
          ],
        );
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.s16,
            wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16,
            HoreliaSpacing.bottomAction(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: HoreliaSpacing.s16),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: HoreliaSpacing.s24,
                  children: [
                    Expanded(child: step),
                    SizedBox(width: 344, child: side),
                  ],
                )
              else ...[
                step,
                const SizedBox(height: HoreliaSpacing.s16),
                side,
              ],
            ],
          ),
        );
      },
    );
  }
}

/// NGW-23-Confirmar: "Fora da jornada da Carla. Marcar mesmo assim?" or "O
/// salão não abre neste dia", asked once, when "Marcar" is tapped (the
/// database decides; question 1 of the boards).
class _OutsideHours extends StatelessWidget {
  const _OutsideHours({required this.asked, required this.flow});

  final BookingNeedsConfirmation asked;
  final BookingFlow flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final names = {for (final person in asked.staff) person.name}.join(', ');
    final title = asked.closedDay
        ? l10n.bookClosedDay
        : l10n.bookOutsideHours(names);
    return Positioned.fill(
      child: Stack(
        children: [
          ModalBarrier(
            color: colors.plum.withValues(alpha: 0.32),
            dismissible: !flow.submitting,
            onDismiss: viewModel.dismissConfirmation,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(HoreliaSpacing.s16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Semantics(
                  scopesRoute: true,
                  namesRoute: true,
                  explicitChildNodes: true,
                  label: title,
                  child: Container(
                    padding: const EdgeInsets.all(HoreliaSpacing.s24),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: HoreliaRadii.cardRadius,
                      boxShadow: HoreliaShadows.card,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Semantics(
                                header: true,
                                liveRegion: true,
                                child: Text(
                                  title,
                                  style: HoreliaTextStyles.titleMd.copyWith(
                                    color: colors.plum,
                                  ),
                                ),
                              ),
                            ),
                            HIconButton(
                              icon: HoreliaIcons.close,
                              label: l10n.bookConfirmClose,
                              small: true,
                              onPressed: flow.submitting
                                  ? null
                                  : viewModel.dismissConfirmation,
                            ),
                          ],
                        ),
                        const SizedBox(height: HoreliaSpacing.s12),
                        Text(
                          l10n.bookConfirmBody,
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.ink,
                          ),
                        ),
                        const SizedBox(height: HoreliaSpacing.s20),
                        HButton.primary(
                          label: l10n.bookConfirmYes,
                          expand: true,
                          loading: flow.submitting,
                          onPressed: flow.submitting ? null : viewModel.confirm,
                        ),
                        const SizedBox(height: HoreliaSpacing.s8),
                        HButton.text(
                          label: l10n.bookConfirmNo,
                          expand: true,
                          onPressed: flow.submitting
                              ? null
                              : () {
                                  viewModel
                                    ..dismissConfirmation()
                                    ..goTo(BookingStep.time);
                                },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
