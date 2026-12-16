import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/professional_step.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/review_step.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/schedule_step.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/service_step.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/unavailable_step.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Booking at a place (CLI-30 to CLI-33 and CLI-37): who, when, review and
/// confirm, in one screen that walks its steps.
class BookingView extends StatelessWidget {
  const BookingView({
    required this.slug,
    this.services = const [],
    this.professionalId,
    this.dayUtc,
    super.key,
  });

  final String slug;

  /// One `ServiceChoice.code` for each service to book.
  final List<String> services;

  /// Who she already chose, when she came from a professional.
  final String? professionalId;

  /// Any instant of the day the calendar opens on, in UTC ("Quero a vaga").
  final DateTime? dayUtc;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<BookingViewModel>(
        param1: (
          slug: slug,
          serviceCodes: services,
          professionalId: professionalId,
          dayUtc: dayUtc,
        ),
      );
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _RefreshOnResume(child: BookingContent(slug: slug)),
  );
}

/// Asks the free times again when the app comes back to the foreground
/// (spec 005, FR-031).
class _RefreshOnResume extends StatefulWidget {
  const _RefreshOnResume({required this.child});

  final Widget child;

  @override
  State<_RefreshOnResume> createState() => _RefreshOnResumeState();
}

class _RefreshOnResumeState extends State<_RefreshOnResume> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _resume);
  }

  void _resume() => unawaited(context.read<BookingViewModel>().refreshTimes());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class BookingContent extends StatelessWidget {
  const BookingContent({required this.slug, super.key});

  final String slug;

  void _back(BuildContext context) {
    switch (context.read<BookingViewModel>().back()) {
      case BookingBack.stepped || BookingBack.busy:
        return;
      case BookingBack.close:
        context.canPop() ? context.pop() : PlaceRoute(slug: slug).go(context);
    }
  }

  Future<void> _confirm(BuildContext context) async {
    final outcome = await context.read<BookingViewModel>().confirm();
    if (!context.mounted) return;
    switch (outcome) {
      case BookingConfirm.needsSignIn:
        // A guest signs in over the review and comes back to it as she left
        // it (the entry flow ends on the screen that opened it).
        unawaited(const SignInRoute().push<void>(context));
      case BookingConfirm.needsProfile:
        // The same for a sign-up still to finish (spec 003, FR-019).
        unawaited(const SignUpRoute().push<void>(context));
      case BookingConfirm.done ||
          BookingConfirm.unavailable ||
          BookingConfirm.priceChanged ||
          BookingConfirm.choiceGone ||
          BookingConfirm.failed ||
          BookingConfirm.ignored:
        break;
    }
  }

  void _waitlist(BuildContext context, BookingReady state) {
    final day = state.taken ?? state.day;
    if (day == null) return;
    unawaited(waitlistRouteOf(state.draft, day).push<void>(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<BookingViewModel, BookingState>(
      listenWhen: (before, now) => now is BookingDone,
      listener: (context, state) {
        if (state is BookingDone) {
          BookingDoneRoute(id: state.outcome.appointment.id)
              .pushReplacement(context);
        }
      },
      builder: (context, state) {
        // While it books, the gesture does not close it either; otherwise
        // the gesture walks the steps back like the button.
        final holds =
            state is BookingReady && (state.submitting || state.hasStepBefore);
        return PopScope(
          canPop: !holds,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<BookingViewModel>().back();
          },
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: switch (state) {
                BookingInitial() || BookingLoading() || BookingDone() =>
                  _Skeleton(label: l10n.loading, onBack: () => _back(context)),
                BookingFailure(:final failure) => _Plain(
                  onBack: () => _back(context),
                  child: _failure(context, l10n, failure),
                ),
                BookingNoServices(:final serviceLeft) => _Plain(
                  onBack: () => _back(context),
                  child: HStateView(
                    icon: HoreliaIcons.calendar,
                    title: serviceLeft
                        ? l10n.bookingServiceLeftTitle
                        : l10n.bookingNoServicesTitle,
                    message: serviceLeft
                        ? l10n.bookingServiceLeftMessage
                        : l10n.bookingNoServicesMessage,
                    actionLabel: l10n.bookingSeeServices,
                    onAction: () => PlaceRoute(slug: slug).go(context),
                  ),
                ),
                BookingPickService(:final place) => Column(
                  children: [
                    BookingHeader(place: place, onBack: () => _back(context)),
                    Expanded(child: ServiceStep(state: state)),
                  ],
                ),
                BookingReady() => _ready(context, l10n, state),
              },
            ),
            bottomNavigationBar: state is BookingReady
                ? switch (state.step) {
                    BookingStep.professional => ProfessionalFooter(
                      state: state,
                    ),
                    BookingStep.schedule => ScheduleFooter(
                      state: state,
                      onWaitlist: () => _waitlist(context, state),
                    ),
                    BookingStep.review => ReviewFooter(
                      state: state,
                      onConfirm: () => unawaited(_confirm(context)),
                    ),
                    BookingStep.unavailable => const UnavailableFooter(),
                  }
                : null,
          ),
        );
      },
    );
  }

  Widget _ready(
    BuildContext context,
    AppLocalizations l10n,
    BookingReady state,
  ) {
    final (step, title) = switch (state.step) {
      BookingStep.professional => (1, l10n.bookingWhoTitle),
      BookingStep.schedule => (2, l10n.bookingWhenTitle),
      BookingStep.review => (3, l10n.bookingReviewTitle),
      BookingStep.unavailable => (null, null),
    };
    return Column(
      children: [
        BookingHeader(
          place: state.draft.place,
          onBack: () => _back(context),
          step: step,
          title: title,
        ),
        Expanded(
          child: switch (state.step) {
            BookingStep.professional => ProfessionalStep(
              // A new list for each service, back at the top.
              key: ValueKey(state.lineIndex),
              state: state,
              nowUtc: state.nowUtc,
            ),
            BookingStep.schedule => ScheduleStep(state: state),
            BookingStep.review => ReviewStep(state: state),
            BookingStep.unavailable => UnavailableStep(
              state: state,
              onWaitlist: () => _waitlist(context, state),
            ),
          },
        ),
      ],
    );
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    // [_Plain] already centers it.
    if (failure case ConflictFailure(
      code: ConflictCodes.establishmentUnavailable,
    )) {
      return HStateView(
        icon: HoreliaIcons.place,
        title: l10n.bookingPlaceUnavailableTitle,
        message: l10n.bookingPlaceUnavailableMessage,
        actionLabel: l10n.bookingGoHome,
        onAction: () => const HomeRoute().go(context),
      );
    }
    return FailureView(
      failure: failure,
      onRetry: context.read<BookingViewModel>().load,
      centered: false,
      notFound: NotFoundContent(
        icon: HoreliaIcons.place,
        title: l10n.bookingPlaceMissingTitle,
        message: l10n.bookingPlaceMissingMessage,
        actionLabel: l10n.bookingSeePlaces,
        onAction: () => const DiscoverRoute().go(context),
      ),
    );
  }
}

/// A state with no booking to show: only the way back above it.
class _Plain extends StatelessWidget {
  const _Plain({required this.onBack, required this.child});

  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: HoreliaSizes.topBar,
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: HoreliaSpacing.s8),
            child: HIconButton(
              icon: HoreliaIcons.back,
              label: AppLocalizations.of(context).back,
              onPressed: onBack,
            ),
          ),
        ),
      ),
      Expanded(
        child: Center(child: SingleChildScrollView(child: child)),
      ),
    ],
  );
}

/// The booking while it loads: the shape of the title and of the options.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.label, required this.onBack});

  final String label;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => _Plain(
    onBack: onBack,
    child: HDelayedLoading(
      child: Semantics(
        label: label,
        liveRegion: true,
        child: const ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.listMargin,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FractionallySizedBox(
                  widthFactor: 0.6,
                  child: HSkeleton(height: HoreliaSkeletonSizes.title),
                ),
                SizedBox(height: HoreliaSpacing.s20),
                HSkeleton(
                  height: HoreliaSkeletonSizes.bookingHeader,
                  borderRadius: HoreliaRadii.cardRadius,
                ),
                SizedBox(height: HoreliaSpacing.s16),
                HSkeleton(
                  height: HoreliaSkeletonSizes.bookingCalendar,
                  borderRadius: HoreliaRadii.cardLgRadius,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
