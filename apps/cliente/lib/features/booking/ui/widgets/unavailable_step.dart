import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/schedule_formatters.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Esse horário acabou de ser reservado" (CLI-37): nothing was booked, and
/// the closest free times are one tap away.
class UnavailableStep extends StatelessWidget {
  const UnavailableStep({
    required this.state,
    required this.onWaitlist,
    super.key,
  });

  final BookingReady state;

  /// Opens the waitlist of the day she wanted.
  final VoidCallback onWaitlist;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BookingViewModel>();
    final taken = state.taken;
    final alternatives = state.alternatives;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        const Center(child: ResultBadge(icon: HoreliaIcons.noSlots)),
        const SizedBox(height: HoreliaSpacing.s20),
        Semantics(
          liveRegion: true,
          child: BookingTitle(
            l10n.bookingTakenTitle,
            centered: true,
            small: true,
          ),
        ),
        if (taken != null) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          Text(
            l10n.bookingTakenMessage(
              formatClock(taken),
              l10n.weekdayName('d${taken.weekday}'),
            ),
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s24),
        if (alternatives.isEmpty)
          Text(
            l10n.bookingNoAlternatives,
            textAlign: TextAlign.center,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          )
        else ...[
          Semantics(
            header: true,
            child: Text(
              l10n.bookingNearest,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          SlotAlternatives(
            slots: alternatives,
            reference: taken,
            onChoose: (slot) => unawaited(viewModel.chooseAlternative(slot)),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s8),
        Center(
          child: HLink(label: l10n.waitlistJoin, onPressed: onWaitlist),
        ),
      ],
    );
  }
}

/// The footer of CLI-37: back to the calendar.
class UnavailableFooter extends StatelessWidget {
  const UnavailableFooter({super.key});

  @override
  Widget build(BuildContext context) => HActionBar(
    children: [
      Expanded(
        child: HButton.primary(
          label: AppLocalizations.of(context).bookingSeeAllTimes,
          expand: true,
          onPressed: context.read<BookingViewModel>().changeTime,
        ),
      ),
    ],
  );
}
