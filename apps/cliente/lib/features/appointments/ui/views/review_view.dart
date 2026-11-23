import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/content_skeleton.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_state.dart';
import 'package:horelia_cliente/features/appointments/ui/view_models/review_view_model.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Avaliar (CLI-44): five large stars with the word of the rating, chips of
/// what she liked, an optional comment and photos. The rating is of the
/// place, not of the professional.
class ReviewView extends StatelessWidget {
  const ReviewView({required this.id, this.appointment, super.key});

  final String id;

  /// The appointment, when the screen that opened this one already has it.
  final Appointment? appointment;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ReviewViewModel>(param1: id, param2: appointment);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: const ReviewContent(),
  );
}

class ReviewContent extends StatefulWidget {
  const ReviewContent({super.key});

  @override
  State<ReviewContent> createState() => _ReviewContentState();
}

class _ReviewContentState extends State<ReviewContent> {
  final TextEditingController _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  void _close() => context.canPop()
      ? context.pop()
      : const AppointmentsRoute(past: true).go(context);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ReviewViewModel>();
    return BlocConsumer<ReviewViewModel, ReviewState>(
      listener: (context, state) {
        // Sent: back to the list, which now shows the rating she gave.
        if (state is ReviewDone) _close();
      },
      // Sending: neither the close button nor back closes it until it answers.
      builder: (context, state) => PopScope(
        canPop: !(state is ReviewSuccess && state.submitting),
        child: Scaffold(
          body: Stack(
            children: [
              const Positioned(top: -90, left: 0, right: 0, child: HGlow()),
              SafeArea(
                bottom: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: HoreliaSpacing.s8,
                        vertical: HoreliaSpacing.s4,
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: HIconButton(
                          icon: HoreliaIcons.close,
                          label: l10n.portfolioClose,
                          onPressed: state is ReviewSuccess && state.submitting
                              ? null
                              : _close,
                        ),
                      ),
                    ),
                    Expanded(
                      child: switch (state) {
                        ReviewInitial() ||
                        ReviewLoading() ||
                        ReviewDone() => _ReviewSkeleton(label: l10n.loading),
                        ReviewFailure(:final failure) => _failure(
                          l10n,
                          failure,
                        ),
                        ReviewUnavailable(:final appointment) => _unavailable(
                          l10n,
                          appointment,
                        ),
                        ReviewSuccess() => _form(l10n, state),
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: state is ReviewSuccess
              ? HActionBar(
                  children: [
                    Expanded(
                      child: HButton.primary(
                        label: state.submitting
                            ? l10n.reviewSending
                            : l10n.reviewSend,
                        loading: state.submitting,
                        onPressed: state.rating == 0
                            ? null
                            : () => unawaited(
                                viewModel.submit(text: _comment.text),
                              ),
                      ),
                    ),
                  ],
                )
              : null,
        ),
      ),
    );
  }

  /// Nothing to rate here: says why and leads back to her appointments.
  Widget _unavailable(AppLocalizations l10n, Appointment appointment) {
    final rated = appointment.rating != null;
    return Center(
      child: SingleChildScrollView(
        child: HStateView(
          icon: HoreliaIcons.review,
          title: rated ? l10n.reviewAlreadyTitle : l10n.reviewNotPossibleTitle,
          message: rated
              ? l10n.reviewAlreadyMessage
              : l10n.reviewNotPossibleMessage,
          actionLabel: l10n.reviewSeeAppointments,
          onAction: () => const AppointmentsRoute(past: true).go(context),
        ),
      ),
    );
  }

  Widget _failure(AppLocalizations l10n, AppFailure failure) => FailureView(
    failure: failure,
    onRetry: context.read<ReviewViewModel>().load,
  );

  Widget _form(AppLocalizations l10n, ReviewSuccess state) {
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ReviewViewModel>();
    final appointment = state.appointment;
    final failure = state.failure;
    final question = HoreliaTextStyles.body.copyWith(
      color: colors.plum,
      fontWeight: FontWeight.w600,
    );
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        0,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.reviewTitle,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: HoreliaSpacing.s10,
          children: [
            appointmentPlaceLogo(appointment.place, size: 32),
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: appointment.place.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  children: [
                    TextSpan(
                      text: ' · ${appointment.serviceNames.join(' · ')}',
                      style: TextStyle(
                        color: colors.muted,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
            ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Center(
          child: HRatingInput(
            semanticLabel: l10n.reviewStarsLabel,
            value: state.rating,
            onChanged: state.submitting ? null : viewModel.setRating,
            starLabel: l10n.reviewStar,
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s4),
        Semantics(
          liveRegion: true,
          child: Text(
            // The line keeps its height while no star is chosen.
            state.rating == 0 ? ' ' : l10n.reviewWord('r${state.rating}'),
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.bodyLg.copyWith(
              color: colors.plum,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s20),
        Text(l10n.reviewPraiseQuestion, style: question),
        // Each chip brings 4 of touch margin above and below.
        const SizedBox(height: HoreliaSpacing.s6),
        Wrap(
          spacing: HoreliaSpacing.s8,
          children: [
            for (final praise in ReviewPraise.values)
              HChip(
                label: l10n.reviewPraise(praise.name),
                selected: state.praises.contains(praise),
                onPressed: () => viewModel.togglePraise(praise),
              ),
          ],
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        HTextField(
          label: l10n.reviewCommentLabel,
          labelSuffix: l10n.optionalSuffix,
          hintText: l10n.reviewCommentHint,
          controller: _comment,
          maxLines: 3,
          enabled: !state.submitting,
          textCapitalization: TextCapitalization.sentences,
        ),
        const SizedBox(height: HoreliaSpacing.s12),
        Row(
          spacing: HoreliaSpacing.s10,
          children: [
            HPressable(
              semanticLabel: l10n.reviewAddPhoto,
              onPressed: () =>
                  HToast.show(context, message: l10n.reviewPhotoDemo),
              builder: (context, states) => HDashedBox(
                color: colors.taupe,
                borderRadius: HoreliaRadii.thumbRadius,
                child: SizedBox.square(
                  dimension: 64,
                  child: Icon(
                    HoreliaIcons.photo,
                    size: HoreliaSizes.iconLg,
                    color: colors.plum,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Text(
                l10n.reviewPhotoHint,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ),
          ],
        ),
        if (failure != null) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          actionFailureNotice(
            l10n,
            failure,
            lead: l10n.reviewFailedLead,
            message: l10n.appointmentTryAgainSoon,
          ),
        ],
      ],
    );
  }
}

/// Avaliar while the appointment loads: the title, the place, the stars and
/// the comment, where they will be.
class _ReviewSkeleton extends StatelessWidget {
  const _ReviewSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => ContentSkeleton(
    label: label,
    padding: const EdgeInsets.fromLTRB(
      HoreliaSpacing.listMargin,
      0,
      HoreliaSpacing.listMargin,
      HoreliaSpacing.s24,
    ),
    blocks: const [
      SkeletonLine(
        widthFactor: 0.6,
        height: HoreliaSkeletonSizes.title,
        centered: true,
      ),
      SizedBox(height: HoreliaSpacing.s12),
      SkeletonLine(
        widthFactor: 0.5,
        height: HoreliaSkeletonSizes.label,
        centered: true,
      ),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(
        widthFactor: 0.7,
        height: HoreliaSizes.touchTarget,
        centered: true,
        borderRadius: HoreliaRadii.pillRadius,
      ),
      SizedBox(height: HoreliaSpacing.s24),
      SkeletonLine(widthFactor: 0.55, height: HoreliaSkeletonSizes.label),
      SizedBox(height: HoreliaSpacing.s12),
      HSkeleton(
        height: HoreliaSkeletonSizes.reviewCard,
        borderRadius: HoreliaRadii.cardRadius,
      ),
    ],
  );
}
