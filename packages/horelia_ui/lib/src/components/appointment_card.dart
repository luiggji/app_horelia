import 'package:flutter/material.dart';
import 'package:horelia_ui/src/components/button.dart';
import 'package:horelia_ui/src/components/dashed.dart';
import 'package:horelia_ui/src/components/link.dart';
import 'package:horelia_ui/src/components/pressable.dart';
import 'package:horelia_ui/src/icons/horelia_icons.dart';
import 'package:horelia_ui/src/tokens/horelia_colors.dart';
import 'package:horelia_ui/src/tokens/horelia_motion.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';
import 'package:horelia_ui/src/tokens/horelia_shadows.dart';
import 'package:horelia_ui/src/tokens/horelia_sizes.dart';
import 'package:horelia_ui/src/tokens/horelia_spacing.dart';
import 'package:horelia_ui/src/tokens/horelia_text_styles.dart';

/// Whether the device font is enlarged enough for one-line texts to need a
/// second line instead of being cut.
bool _largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(14) > 14 * 1.3;

/// An appointment that is still to come, on the list (DS-04, "Horário
/// marcado · na lista"; CLI-40): the date block in baby pink, the time and
/// how long it takes, the place with its small logo, the services and the
/// status tag. The whole top opens the appointment.
///
/// When the place asks for it, the card gets a footer with a question and a
/// button ([promptLabel], [promptActionLabel]): "Você vem?" and "Confirmar
/// presença".
class HAppointmentCard extends StatelessWidget {
  /// Creates the card.
  const HAppointmentCard({
    required this.weekday,
    required this.day,
    required this.month,
    required this.time,
    required this.duration,
    required this.placeName,
    required this.placeLogo,
    required this.services,
    required this.status,
    required this.semanticLabel,
    required this.onPressed,
    this.promptLabel,
    this.promptActionLabel,
    this.onPromptAction,
    this.promptLoading = false,
    super.key,
  });

  /// The day of the week in three letters: "SEX".
  final String weekday;

  /// The day of the month: "13".
  final String day;

  /// The month in three letters: "nov".
  final String month;

  /// When it starts: "15:00".
  final String time;

  /// How long it takes: "2h".
  final String duration;

  /// The name of the place.
  final String placeName;

  /// The logo of the place, 20 wide (`HPlaceMonogram`).
  final Widget placeLogo;

  /// The services, in one line: "Escova modelada · Manicure em gel".
  final String services;

  /// Where it stands, usually an `HTag`.
  final Widget status;

  /// The whole appointment in a sentence, for screen readers.
  final String semanticLabel;

  /// Opens the appointment.
  final VoidCallback? onPressed;

  /// The question of the footer: "Você vem?". Null hides the footer.
  final String? promptLabel;

  /// The button of the footer: "Confirmar presença".
  final String? promptActionLabel;

  /// Called by the button of the footer.
  final VoidCallback? onPromptAction;

  /// Shows the ring in the button of the footer.
  final bool promptLoading;

  // The most the button of the footer takes, so the question always fits.
  static const double _promptWidth = 220;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final hasPrompt = promptLabel != null && promptActionLabel != null;
    final lines = _largeText(context) ? 2 : 1;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HPressable(
            onPressed: onPressed,
            semanticLabel: semanticLabel,
            builder: (context, states) => AnimatedContainer(
              duration: HoreliaMotion.of(context, HoreliaMotion.tap),
              color: states.contains(WidgetState.pressed)
                  ? colors.ink.withValues(alpha: 0.04)
                  : colors.surface,
              padding: EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s14,
                HoreliaSpacing.s14,
                HoreliaSpacing.s10,
                hasPrompt ? HoreliaSpacing.s12 : HoreliaSpacing.s14,
              ),
              child: Row(
                spacing: HoreliaSpacing.s14,
                children: [
                  _DateBlock(weekday: weekday, day: day, month: month),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: time,
                            children: [
                              TextSpan(
                                text: ' · $duration',
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            ],
                          ),
                          style: HoreliaTextStyles.label.copyWith(
                            color: colors.plum,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          spacing: HoreliaSpacing.s6,
                          children: [
                            placeLogo,
                            Flexible(
                              child: Text(
                                placeName,
                                maxLines: lines,
                                overflow: TextOverflow.ellipsis,
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          services,
                          maxLines: lines,
                          overflow: TextOverflow.ellipsis,
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.muted,
                          ),
                        ),
                        const SizedBox(height: HoreliaSpacing.s8),
                        status,
                      ],
                    ),
                  ),
                  Icon(
                    HoreliaIcons.open,
                    size: HoreliaSizes.iconMd,
                    color: colors.muted,
                  ),
                ],
              ),
            ),
          ),
          if (hasPrompt) ...[
            Container(height: HoreliaSizes.strokeHairline, color: colors.line),
            Padding(
              // The button is drawn 44 high in a touch height of 48.
              padding: const EdgeInsetsDirectional.fromSTEB(
                HoreliaSpacing.s14,
                HoreliaSpacing.s6,
                HoreliaSpacing.s10,
                HoreliaSpacing.s8,
              ),
              child: Row(
                spacing: HoreliaSpacing.s12,
                children: [
                  Expanded(
                    child: Text(
                      promptLabel!,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.plum,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _promptWidth),
                    child: HButton.outline(
                      label: promptActionLabel!,
                      size: HButtonSize.compact,
                      expand: false,
                      loading: promptLoading,
                      onPressed: onPromptAction,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The date block of the appointment card: 60 × 72 in baby pink, with the
/// day of the week, the day in Playfair 28 and the month.
class _DateBlock extends StatelessWidget {
  const _DateBlock({
    required this.weekday,
    required this.day,
    required this.month,
  });

  final String weekday;
  final String day;
  final String month;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        constraints: const BoxConstraints(minWidth: 60, minHeight: 72),
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s6,
          vertical: HoreliaSpacing.s4,
        ),
        decoration: BoxDecoration(
          color: colors.babyPink,
          borderRadius: HoreliaRadii.fieldRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekday,
              maxLines: 1,
              style: HoreliaTextStyles.overline.copyWith(color: colors.plum),
            ),
            Text(
              day,
              maxLines: 1,
              style: HoreliaTextStyles.titleLg.copyWith(
                height: 30 / 28,
                color: colors.plum,
              ),
            ),
            Text(
              month,
              maxLines: 1,
              style: HoreliaTextStyles.caption.copyWith(
                color: colors.plum,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An appointment that is over (DS-04, "Horário que já passou"; CLI-40,
/// Anteriores): no date block. The place and the date on top, the service,
/// who attended and how much it was, and the actions in the footer.
class HPastAppointmentCard extends StatelessWidget {
  /// Creates the card.
  const HPastAppointmentCard({
    required this.placeName,
    required this.placeLogo,
    required this.date,
    required this.title,
    required this.caption,
    required this.linkLabel,
    required this.onLink,
    this.tag,
    this.actionLabel,
    this.onAction,
    this.note,
    super.key,
  });

  /// The name of the place.
  final String placeName;

  /// The logo of the place, 24 wide (`HPlaceMonogram`).
  final Widget placeLogo;

  /// When it was: "2 de nov.".
  final String date;

  /// The services: "Manicure em gel".
  final String title;

  /// Who attended and the price: "com Bianca · R$ 85,00".
  final String caption;

  /// The link on the left of the footer: "Agendar de novo".
  final String linkLabel;

  /// Called by the link.
  final VoidCallback? onLink;

  /// A tag next to the title, such as a neutral "Cancelado por você".
  final Widget? tag;

  /// The small outline button on the right of the footer: "Avaliar".
  final String? actionLabel;

  /// Called by the button.
  final VoidCallback? onAction;

  /// What takes the place of the button when there is nothing to do, such as
  /// "Você avaliou" with the star and the rating.
  final Widget? note;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.s16,
        HoreliaSpacing.s14,
        HoreliaSpacing.s16,
        HoreliaSpacing.s4,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              placeLogo,
              Expanded(
                child: Text(
                  placeName,
                  maxLines: _largeText(context) ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                date,
                maxLines: 1,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                title,
                style: HoreliaTextStyles.label.copyWith(color: colors.plum),
              ),
              ?tag,
            ],
          ),
          Text(
            caption,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s10),
          Container(height: HoreliaSizes.strokeHairline, color: colors.line),
          // The link is 48 high, so the footer needs less room around it.
          Padding(
            padding: const EdgeInsets.only(top: HoreliaSpacing.s4),
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: HLink(label: linkLabel, onPressed: onLink),
                  ),
                ),
                if (actionLabel != null)
                  _SmallOutlineButton(label: actionLabel!, onPressed: onAction)
                else
                  ?note,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The outline button of 36 in the footer of a past appointment ("Avaliar"),
/// with a touch height of 48.
class _SmallOutlineButton extends StatelessWidget {
  const _SmallOutlineButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  static const double _height = 36;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      semanticLabel: label,
      builder: (context, states) {
        final pressed = states.contains(WidgetState.pressed);
        final color = onPressed == null
            ? colors.muted
            : (pressed ? colors.raspberryPressed : colors.raspberry);
        return Padding(
          padding: const EdgeInsets.symmetric(
            vertical: (HoreliaSizes.touchTarget - _height) / 2,
          ),
          child: AnimatedContainer(
            duration: HoreliaMotion.of(context, HoreliaMotion.tap),
            constraints: const BoxConstraints(
              minHeight: _height,
              minWidth: HoreliaSizes.touchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s20),
            decoration: BoxDecoration(
              color: pressed ? colors.raspberry.withValues(alpha: 0.06) : null,
              borderRadius: HoreliaRadii.pillRadius,
              border: Border.all(
                color: onPressed == null ? colors.line : color,
                width: HoreliaSizes.strokeEmphasis,
              ),
              boxShadow: states.contains(WidgetState.focused)
                  ? HoreliaShadows.focusRing
                  : null,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                label,
                style: HoreliaTextStyles.body.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// A place on the waitlist (DS-04, "Lista de espera"; CLI-40): dashed outline
/// and no shadow, because it is not an appointment yet.
class HWaitlistCard extends StatelessWidget {
  /// Creates the card.
  const HWaitlistCard({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionSemanticLabel,
    required this.onAction,
    super.key,
  });

  /// The place and the service: "Espaço Dália · Limpeza de pele".
  final String title;

  /// The day and the part of the day: "Sáb, 14 nov · manhã ou tarde".
  final String subtitle;

  /// The link on the right: "Sair".
  final String actionLabel;

  /// What the link does, in full, for screen readers.
  final String actionSemanticLabel;

  /// Called by the link.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final lines = _largeText(context) ? 3 : 1;
    return HDashedBox(
      color: colors.taupe,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          HoreliaSpacing.s14,
          HoreliaSpacing.s10,
          HoreliaSpacing.s8,
          HoreliaSpacing.s10,
        ),
        child: Row(
          spacing: HoreliaSpacing.s14,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colors.surface,
                ),
                child: Icon(
                  HoreliaIcons.waitlist,
                  size: 22,
                  color: colors.plum,
                ),
              ),
            ),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: lines,
                    overflow: TextOverflow.ellipsis,
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            // As `HLink`, but read with the full name of what it does. The
            // touch area of 48 gives the 8 of room on each side of the word.
            HPressable(
              onPressed: onAction,
              semanticLabel: actionSemanticLabel,
              builder: (context, states) => ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: HoreliaSizes.touchTarget,
                  minWidth: HoreliaSizes.touchTarget,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    actionLabel,
                    style: HoreliaTextStyles.body.copyWith(
                      color: onAction == null
                          ? colors.muted
                          : states.contains(WidgetState.pressed)
                          ? colors.plum
                          : colors.raspberry,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of the route of an [HAppointmentTicket]: a service, who does it
/// and when it starts.
@immutable
class HTicketLine {
  /// Creates a line.
  const HTicketLine({required this.title, required this.time, this.detail});

  /// The service: "Escova modelada".
  final String title;

  /// Who does it: "Ana Paula".
  final String? detail;

  /// When it starts: "15:00".
  final String time;
}

/// The appointment as a ticket (DS-04, "Cartão do horário"): on the review,
/// on "Horário marcado" (CLI-35) and on the detail (CLI-41). Corner 20, the
/// raised shadow, a strip of 5 in the color of the place, its logo and
/// address, the day and the time in Playfair, the cut of a ticket and the
/// route with the time of each service.
///
/// The color of the place only goes on the strip and on the ring of the
/// logo, never on a button or a large area (DS-02).
class HAppointmentTicket extends StatelessWidget {
  /// Creates the ticket.
  const HAppointmentTicket({
    required this.accentColor,
    required this.placeLogo,
    required this.placeName,
    required this.placeAddress,
    required this.dayLabel,
    required this.day,
    required this.timeLabel,
    required this.time,
    required this.lines,
    required this.totalLabel,
    required this.total,
    this.onPlacePressed,
    this.placeSemanticLabel,
    this.status,
    super.key,
  });

  /// The color the place chose, for the strip on top.
  final Color accentColor;

  /// The logo of the place, 44 wide (`HPlaceMonogram`).
  final Widget placeLogo;

  /// The name of the place.
  final String placeName;

  /// Where it is: "Rua das Flores, 120 · Centro".
  final String placeAddress;

  /// The day of the week, above the date: "SEXTA".
  final String dayLabel;

  /// The date: "13 de novembro".
  final String day;

  /// The word above the time: "HORÁRIO".
  final String timeLabel;

  /// When it starts: "15:00".
  final String time;

  /// The services, in order.
  final List<HTicketLine> lines;

  /// What the total is: "Total, pago no salão".
  final String totalLabel;

  /// The total: "R$ 145,00".
  final String total;

  /// Opens the place; with it, the header shows the arrow.
  final VoidCallback? onPlacePressed;

  /// What the header opens, for screen readers.
  final String? placeSemanticLabel;

  /// Its situation under the day and the time, when it is worth telling:
  /// the tag "Aguardando o salão confirmar" of a request (CLI-35).
  final Widget? status;

  static const double _strip = 5;
  static const double _notch = 16;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final big = HoreliaTextStyles.titleMd.copyWith(color: colors.plum);
    final small = HoreliaTextStyles.overline.copyWith(color: colors.muted);

    Widget header(Set<WidgetState> states) => Container(
      color: states.contains(WidgetState.pressed)
          ? colors.ink.withValues(alpha: 0.04)
          : null,
      padding: const EdgeInsets.symmetric(
        horizontal: HoreliaSpacing.s16,
        vertical: HoreliaSpacing.s12,
      ),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          placeLogo,
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  placeName,
                  style: HoreliaTextStyles.titleSm.copyWith(color: colors.plum),
                ),
                Text(
                  placeAddress,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          if (onPlacePressed != null)
            Icon(
              HoreliaIcons.open,
              size: HoreliaSizes.iconMd,
              color: colors.muted,
            ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: HoreliaRadii.cardLgRadius,
        boxShadow: HoreliaShadows.raised,
      ),
      child: ClipRRect(
        borderRadius: HoreliaRadii.cardLgRadius,
        child: ColoredBox(
          color: colors.surface,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: _strip, color: accentColor),
              if (onPlacePressed == null)
                header(const {})
              else
                HPressable(
                  onPressed: onPlacePressed,
                  semanticLabel: placeSemanticLabel,
                  builder: (context, states) => header(states),
                ),
              Container(
                height: HoreliaSizes.strokeHairline,
                color: colors.line,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.s16,
                  HoreliaSpacing.s14,
                  HoreliaSpacing.s16,
                  HoreliaSpacing.s12,
                ),
                child: MergeSemantics(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: HoreliaSpacing.s12,
                    runSpacing: HoreliaSpacing.s8,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(dayLabel, style: small),
                          Text(day, style: big),
                        ],
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        // Side by side, the time hugs the right edge; with
                        // large text it drops below the day, on the left.
                        crossAxisAlignment: _largeText(context)
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.end,
                        children: [
                          Text(timeLabel, style: small),
                          Text(time, style: big),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (status case final status?)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HoreliaSpacing.s16,
                    0,
                    HoreliaSpacing.s16,
                    HoreliaSpacing.s12,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: status,
                  ),
                ),
              // The cut of the ticket: a dashed line between two bites the
              // color of the screen.
              ExcludeSemantics(
                child: SizedBox(
                  height: _notch,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: HoreliaSpacing.s16,
                        ),
                        child: HDashedLine(color: colors.line),
                      ),
                      for (final alignment in const [
                        Alignment.centerLeft,
                        Alignment.centerRight,
                      ])
                        Align(
                          alignment: alignment,
                          child: FractionalTranslation(
                            translation: Offset(alignment.x * 0.5, 0),
                            child: Container(
                              width: _notch,
                              height: _notch,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colors.offWhite,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  HoreliaSpacing.s16,
                  HoreliaSpacing.s10,
                  HoreliaSpacing.s16,
                  HoreliaSpacing.s14,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s8,
                  children: [
                    for (final line in lines)
                      MergeSemantics(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          spacing: HoreliaSpacing.s12,
                          children: [
                            Expanded(
                              child: Text.rich(
                                TextSpan(
                                  text: line.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  children: [
                                    if (line.detail != null)
                                      TextSpan(
                                        text: ' · ${line.detail}',
                                        style: TextStyle(
                                          color: colors.muted,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                                style: HoreliaTextStyles.body.copyWith(
                                  color: colors.ink,
                                ),
                              ),
                            ),
                            Text(
                              line.time,
                              style: HoreliaTextStyles.body.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Container(
                      height: HoreliaSizes.strokeHairline,
                      color: colors.line,
                    ),
                    MergeSemantics(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        spacing: HoreliaSpacing.s12,
                        children: [
                          Expanded(
                            child: Text(
                              totalLabel,
                              style: HoreliaTextStyles.body.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ),
                          Text(
                            total,
                            style: HoreliaTextStyles.body.copyWith(
                              color: colors.plum,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
