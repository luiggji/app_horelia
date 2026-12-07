import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The name of [step] in the steps on top.
String bookingStepLabel(AppLocalizations l10n, BookingStep step) =>
    switch (step) {
      BookingStep.client => l10n.bookStepClient,
      BookingStep.services => l10n.bookStepServices,
      BookingStep.time => l10n.bookStepTime,
      BookingStep.review => l10n.bookStepReview,
    };

/// The four steps on top of "Marcar": done ones with a check, the current
/// one filled; a step that can open is a button.
class BookingSteps extends StatelessWidget {
  const BookingSteps({
    required this.current,
    required this.canOpen,
    required this.onOpen,
    this.compact = false,
    super.key,
  });

  final BookingStep current;
  final bool Function(BookingStep step) canOpen;
  final ValueChanged<BookingStep>? onOpen;

  /// On a phone only the numbers, with the name of the current step.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final currentIndex = BookingStep.values.indexOf(current);
    final items = <Widget>[];
    for (final (index, step) in BookingStep.values.indexed) {
      if (index > 0) {
        items.add(
          Container(
            width: compact ? HoreliaSpacing.s12 : HoreliaSpacing.s24,
            height: HoreliaSizes.strokeHairline,
            color: colors.taupe,
          ),
        );
      }
      final done = index < currentIndex;
      final isCurrent = step == current;
      final tap = onOpen != null && !isCurrent && canOpen(step)
          ? () => onOpen!(step)
          : null;
      items.add(
        Semantics(
          button: tap != null,
          selected: isCurrent,
          label: l10n.bookStepSemantic(index + 1, bookingStepLabel(l10n, step)),
          excludeSemantics: true,
          onTap: tap,
          child: InkWell(
            onTap: tap,
            borderRadius: HoreliaRadii.pillRadius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: HoreliaSizes.touchTarget,
                minWidth: HoreliaSizes.touchTarget,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: HoreliaSpacing.s8,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? colors.raspberry
                          : done
                          ? colors.babyPink
                          : colors.surface,
                      shape: BoxShape.circle,
                      border: isCurrent || done
                          ? null
                          : Border.all(color: colors.taupe),
                    ),
                    child: done
                        ? Icon(
                            HoreliaIcons.selected,
                            size: HoreliaSizes.iconSm,
                            color: colors.raspberry,
                          )
                        : Text(
                            '${index + 1}',
                            style: HoreliaTextStyles.caption.copyWith(
                              color: isCurrent ? colors.white : colors.muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  if (!compact || isCurrent)
                    Text(
                      bookingStepLabel(l10n, step),
                      style: HoreliaTextStyles.body.copyWith(
                        color: isCurrent ? colors.plum : colors.muted,
                        fontWeight: isCurrent
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s8,
      children: items,
    );
  }
}

/// A white card with a title, as the boards draw the steps.
class BookingCard extends StatelessWidget {
  const BookingCard({required this.child, this.title, super.key});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Semantics(
              header: true,
              child: Text(
                title!,
                style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
              ),
            ),
            const SizedBox(height: HoreliaSpacing.s8),
          ],
          child,
        ],
      ),
    );
  }
}

/// An uppercase label over a group ("MANHÃ", "QUEM ATENDE").
class BookingOverline extends StatelessWidget {
  const BookingOverline(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(
      top: HoreliaSpacing.s12,
      bottom: HoreliaSpacing.s8,
    ),
    child: Text(
      text.toUpperCase(),
      style: HoreliaTextStyles.overline.copyWith(
        color: HoreliaColors.of(context).muted,
      ),
    ),
  );
}
