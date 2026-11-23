import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/booking/domain/entities/booking_draft.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The waitlist of [day] for the services of [draft], with the
/// professional she chose for all of them.
WaitlistRoute waitlistRouteOf(BookingDraft draft, ZonedDateTime day) {
  final chosen = {for (final line in draft.lines) line.professional?.id};
  return WaitlistRoute(
    slug: draft.place.slug,
    day: day.utc.toIso8601String(),
    services: [for (final choice in draft.choices) choice.code],
    professional: chosen.length == 1 ? chosen.single : null,
  );
}

/// The logo of [place]: its image, or its initials in the color it chose
/// (DS-02).
Widget placeLogoOf(Place place, {double size = 28}) => HSalonLogo(
  initials: place.identity.initials,
  accent: Color(place.identity.accentColor),
  size: size,
  image: place.identity.logoRef == null
      ? null
      : imageFromRef(place.identity.logoRef!),
);

/// The top of the booking screens: back, "Passo 1 de 3", the place, and the
/// three strokes of the progress. Without [step] it is only back and place.
class BookingHeader extends StatelessWidget {
  const BookingHeader({
    required this.place,
    required this.onBack,
    this.step,
    this.title,
    super.key,
  });

  /// How many steps a booking has.
  static const int steps = 3;

  final Place place;
  final VoidCallback onBack;

  /// From 1 to [steps].
  final int? step;

  /// The title of the step, for screen readers.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final step = this.step;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: HoreliaSizes.topBar),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: HoreliaSpacing.s8,
              end: HoreliaSpacing.listMargin,
            ),
            child: Row(
              children: [
                HIconButton(
                  icon: HoreliaIcons.back,
                  label: l10n.back,
                  onPressed: onBack,
                ),
                if (step != null)
                  ExcludeSemantics(
                    child: Text(
                      l10n.bookingStep(step, steps),
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.plum,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                const SizedBox(width: HoreliaSpacing.s12),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: HoreliaSpacing.s8,
                      children: [
                        ExcludeSemantics(child: placeLogoOf(place)),
                        Flexible(
                          child: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: HoreliaTextStyles.body.copyWith(
                              color: colors.plum,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (step != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              HoreliaSpacing.listMargin,
              HoreliaSpacing.s4,
              HoreliaSpacing.listMargin,
              0,
            ),
            child: Semantics(
              label: l10n.bookingProgressLabel(step, steps, title ?? ''),
              child: Row(
                spacing: HoreliaSpacing.s8,
                children: [
                  for (var index = 0; index < steps; index++)
                    Expanded(
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: index < step ? colors.raspberry : colors.line,
                          borderRadius: HoreliaRadii.pillRadius,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The title of a step, in the display face.
class BookingTitle extends StatelessWidget {
  const BookingTitle(
    this.text, {
    this.centered = false,
    this.small = false,
    super.key,
  });

  final String text;
  final bool centered;

  /// One size down, for a title that takes two lines.
  final bool small;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: centered ? TextAlign.center : TextAlign.start,
      style: (small ? HoreliaTextStyles.titleMd : HoreliaTextStyles.titleLg)
          .copyWith(color: HoreliaColors.of(context).plum),
    ),
  );
}

/// The free times closest to a full day (CLI-32) or to a time that was
/// taken (CLI-37), each with "Escolher".
class SlotAlternatives extends StatelessWidget {
  const SlotAlternatives({
    required this.slots,
    required this.onChoose,
    this.reference,
    super.key,
  });

  /// In order.
  final List<ZonedDateTime> slots;
  final ValueChanged<ZonedDateTime> onChoose;

  /// The time she wanted: with it each line says how far it is from it.
  final ZonedDateTime? reference;

  String? _caption(AppLocalizations l10n, ZonedDateTime slot) {
    final wanted = reference;
    if (wanted == null) return null;
    // A day with a clock change has 23 or 25 hours, so the hours are rounded.
    final days =
        (slot.startOfDay().utc.difference(wanted.startOfDay().utc).inHours / 24)
            .round();
    if (days == 0) return l10n.bookingSameDay;
    if (days < 0) return l10n.bookingDaysEarlier(-days);
    return slot.hour == wanted.hour && slot.minute == wanted.minute
        ? l10n.bookingSameTimeLater(days)
        : l10n.bookingDaysLater(days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final large = HoreliaTextScale.isLarge(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.soft,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, slot) in slots.indexed) ...[
            if (index > 0) Divider(height: 1, thickness: 1, color: colors.line),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s16,
                vertical: HoreliaSpacing.s10,
              ),
              child: MergeSemantics(
                child: Flex(
                  direction: large ? Axis.vertical : Axis.horizontal,
                  crossAxisAlignment: large
                      ? CrossAxisAlignment.start
                      : CrossAxisAlignment.center,
                  spacing: HoreliaSpacing.s8,
                  children: [
                    Flexible(
                      flex: large ? 0 : 1,
                      fit: large ? FlexFit.loose : FlexFit.tight,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.summaryDayTime(
                              capitalize(formatDeadlineDay(l10n, slot)),
                              formatTime(slot),
                            ),
                            style: HoreliaTextStyles.bodyLg.copyWith(
                              color: colors.plum,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_caption(l10n, slot) case final caption?)
                            Text(
                              caption,
                              style: HoreliaTextStyles.caption.copyWith(
                                color: colors.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    HButton.outline(
                      label: l10n.bookingChoose,
                      size: HButtonSize.compact,
                      onPressed: () => onChoose(slot),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The mark on top of a result: an icon in a circle with three dots around
/// it, as on CLI-35 and CLI-37.
class ResultBadge extends StatelessWidget {
  const ResultBadge({required this.icon, this.filled = false, super.key});

  final IconData icon;

  /// Framboesa with a white icon, for what went well at once.
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    Widget dot(double size, Color color) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 112,
        height: 88,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: filled ? colors.raspberry : colors.surface,
                shape: BoxShape.circle,
                boxShadow: filled ? HoreliaShadows.action : HoreliaShadows.card,
              ),
              child: Icon(
                icon,
                size: 28,
                color: filled ? colors.white : colors.plum,
              ),
            ),
            Positioned(left: 8, top: 14, child: dot(10, colors.lilac)),
            Positioned(right: 14, top: 2, child: dot(6, colors.raspberry)),
            Positioned(right: 8, bottom: 14, child: dot(8, colors.taupe)),
          ],
        ),
      ),
    );
  }
}
