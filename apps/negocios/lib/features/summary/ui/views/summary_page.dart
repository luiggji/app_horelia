import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_state.dart';
import 'package:horelia_negocios/features/summary/ui/view_models/summary_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Dezembro de 2026".
String summaryMonthName(AppLocalizations l10n, SummaryMonth month) {
  final name = l10n.monthName('m${month.month}');
  return l10n.summaryMonthName(
    name.isEmpty ? name : name[0].toUpperCase() + name.substring(1),
    month.year,
  );
}

/// A rate as "8%".
String summaryPercent(AppLocalizations l10n, double rate) =>
    l10n.summaryPercent('${(rate * 100).round()}');

/// NGW-36, the summary (`/e/:id/summary?month=YYYY-MM`): only the owner.
/// Never a price, a way to pay nor a link to buy (FR-032).
class SummaryPage extends StatelessWidget {
  const SummaryPage({required this.establishmentId, this.month, super.key});

  final String establishmentId;

  /// The month of the address; null or invalid opens the current one.
  final SummaryMonth? month;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<SummaryViewModel>(param1: establishmentId);
      unawaited(viewModel.open(month));
      return viewModel;
    },
    child: _Summary(establishmentId: establishmentId),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final status = getIt.isRegistered<AccessGate>()
        ? getIt<AccessGate>().current(establishmentId)?.establishmentStatus
        : null;
    // Before the approval there is no trial yet (rule 15: a way out).
    if (status == EstablishmentStatus.draft ||
        status == EstablishmentStatus.pendingReview) {
      return SalonShell(
        establishmentId: establishmentId,
        area: SalonArea.summary,
        child: Center(
          child: HStateView(
            icon: HoreliaIcons.time,
            title: l10n.summaryBeforeApproval,
            message: l10n.summaryBeforeApprovalMessage,
            actionLabel: l10n.summaryBeforeApprovalAction,
            onAction: () =>
                goToSalonArea(context, establishmentId, SalonArea.start),
          ),
        ),
      );
    }
    return BlocBuilder<SummaryViewModel, SummaryState>(
      builder: (context, state) {
        final viewModel = context.read<SummaryViewModel>();
        final summary = switch (state) {
          SummaryReady(:final summary) => summary,
          SummaryLoading(:final kept) => kept,
          _ => null,
        };
        return SalonShell(
          establishmentId: establishmentId,
          area: SalonArea.summary,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s16,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.summaryTitle,
                        style: HoreliaTextStyles.titleLg.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                    ...switch (state) {
                      SummaryOwnerOnly() => [
                        HStateView(
                          icon: HoreliaIcons.locked,
                          title: l10n.summaryOwnerOnlyTitle,
                          message: l10n.summaryOwnerOnlyMessage,
                        ),
                      ],
                      SummaryFailure(:final failure) => [
                        HStateView(
                          icon: failureMessage(l10n, failure).icon,
                          title: failureMessage(l10n, failure).title,
                          message: l10n.summaryLoadFailed,
                          actionLabel: l10n.bannerRetry,
                          onAction: () => unawaited(viewModel.retry()),
                        ),
                      ],
                      SummaryLoading() when summary == null => [
                        Semantics(
                          label: l10n.loading,
                          liveRegion: true,
                          excludeSemantics: true,
                          child: const Column(
                            spacing: HoreliaSpacing.s12,
                            children: [
                              HSkeleton(
                                height: 120,
                                borderRadius: HoreliaRadii.cardRadius,
                              ),
                              HSkeleton(
                                height: 220,
                                borderRadius: HoreliaRadii.cardRadius,
                              ),
                            ],
                          ),
                        ),
                      ],
                      _ => [
                        _PlanCard(summary: summary!),
                        _MonthCard(
                          state: state,
                          summary: summary,
                          currentMonth: viewModel.currentMonth,
                          onPrevious: () => unawaited(viewModel.previous()),
                          onNext: () => unawaited(viewModel.next()),
                        ),
                      ],
                    },
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

String _day(AppLocalizations l10n, DateTime day) =>
    formatShortDay(SalonDate(day.year, day.month, day.day));

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.summary});

  final SalonSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final plan = summary.plan;
    final trial = summary.trial;
    final (title, lead, message) = switch ((plan, trial)) {
      (final SummaryPlan plan, _) => (
        l10n.summaryPlanTitle(plan.name),
        null,
        plan.activatedAt == null
            ? null
            : l10n.summaryPlanActivated(
                formatShortDay(
                  SalonDate.of(
                    plan.activatedAt!,
                    EstablishmentTimeZone.saoPaulo,
                  ),
                ),
              ),
      ),
      (_, final SummaryTrial trial) when trial.ended => (
        l10n.summaryTrialTitle,
        null,
        l10n.summaryTrialEnded,
      ),
      (_, final SummaryTrial trial) => (
        l10n.summaryTrialTitle,
        l10n.summaryTrialLeft(trial.daysLeft),
        trial.endingSoon
            ? l10n.summaryTrialEnding(_day(l10n, trial.endsOn))
            : l10n.summaryTrialUntil(_day(l10n, trial.endsOn)),
      ),
      _ => (l10n.summaryTrialTitle, null, null),
    };
    final limit = plan?.staffLimit;
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Wrap(
            spacing: HoreliaSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
              ),
              if (lead != null)
                HTag(
                  label: lead,
                  tone: trial?.endingSoon ?? false
                      ? HTagTone.warning
                      : HTagTone.highlight,
                ),
            ],
          ),
          if (message != null)
            Text(
              message,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            l10n.summaryStaffTitle,
            style: HoreliaTextStyles.label.copyWith(color: colors.muted),
          ),
          Text(
            limit == null
                ? l10n.summaryStaffCount(summary.activeStaff)
                : l10n.summaryStaffLimit(summary.activeStaff, limit),
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          ),
          if (limit == null)
            Text(
              l10n.summaryNoLimit,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          if (summary.overLimit)
            HAlert(tone: HAlertTone.warning, message: l10n.summaryOverLimit),
        ],
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    required this.state,
    required this.summary,
    required this.currentMonth,
    required this.onPrevious,
    required this.onNext,
  });

  final SummaryState state;
  final SalonSummary summary;
  final SummaryMonth currentMonth;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final month = switch (state) {
      SummaryLoading(:final month) || SummaryReady(:final month) => month,
      _ => currentMonth,
    };
    final loading = state is SummaryLoading;
    final numbers = summary.numbers;
    final finished = numbers.completed + numbers.noShow;
    Widget number(int value, String label, [String? detail]) => SizedBox(
      width: 168,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
          Text(
            label,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          if (detail != null)
            Text(
              detail,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
        ],
      ),
    );
    Widget rate(double? value, String label, String detail) => SizedBox(
      width: 260,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value == null
                ? l10n.summaryNoAppointments
                : summaryPercent(l10n, value),
            style:
                (value == null
                        ? HoreliaTextStyles.label
                        : HoreliaTextStyles.titleLg)
                    .copyWith(color: colors.plum),
          ),
          Text(
            label,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          if (value != null)
            Text(
              detail,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
        ],
      ),
    );
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s16,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.summaryMonthTitle,
                  style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
                ),
              ),
              IconButton(
                tooltip: l10n.summaryPrevMonth,
                icon: const Icon(HoreliaIcons.previous),
                onPressed: loading ? null : onPrevious,
              ),
              Semantics(
                liveRegion: true,
                child: Text(
                  summaryMonthName(l10n, month),
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
              ),
              IconButton(
                tooltip: l10n.summaryNextMonth,
                icon: const Icon(HoreliaIcons.forward),
                onPressed: loading || month == currentMonth ? null : onNext,
              ),
            ],
          ),
          if (loading) const LinearProgressIndicator(),
          Wrap(
            spacing: HoreliaSpacing.s16,
            runSpacing: HoreliaSpacing.s16,
            children: [
              number(numbers.booked, l10n.summaryBooked),
              number(numbers.completed, l10n.summaryCompleted),
              number(numbers.noShow, l10n.summaryNoShow),
              number(
                numbers.cancelledByClient,
                l10n.summaryCancelledClient,
                l10n.summaryCancelledLate(numbers.cancelledLate),
              ),
              number(numbers.cancelledBySalon, l10n.summaryCancelledSalon),
            ],
          ),
          Wrap(
            spacing: HoreliaSpacing.s16,
            runSpacing: HoreliaSpacing.s16,
            children: [
              rate(
                numbers.noShowRate,
                l10n.summaryNoShowRate,
                l10n.summaryNoShowRateDetail(numbers.noShow, finished),
              ),
              rate(
                numbers.lateCancelRate,
                l10n.summaryLateRate,
                l10n.summaryLateRateDetail(
                  numbers.cancelledLate,
                  numbers.booked,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
