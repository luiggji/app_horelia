import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Com quem?" (CLI-30): for the service on screen, "Sem preferência" or one
/// of the professionals who do it.
class ProfessionalStep extends StatelessWidget {
  const ProfessionalStep({
    required this.state,
    required this.nowUtc,
    super.key,
  });

  final BookingReady state;

  /// Now, to say "Hoje" and "Amanhã" on the next free time of each one.
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<BookingViewModel>();
    final line = state.line;
    final choice = line.choice;
    final count = state.draft.lines.length;
    final accent = Color(state.draft.place.identity.accentColor);
    final candidates = state.lineCandidates;
    final single = HoreliaTextScale.isLarge(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s20,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        BookingTitle(l10n.bookingWhoTitle),
        const SizedBox(height: HoreliaSpacing.s12),
        Row(
          spacing: HoreliaSpacing.s12,
          children: [
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: HoreliaRadii.thumbRadius,
                child: Image(
                  image: imageFromRef(choice.service.imageRef),
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    choice.service.name,
                    style: HoreliaTextStyles.bodyLg.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${formatDuration(l10n, choice.durationMinutes)} · '
                    '${choice.price.format()}',
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            if (count > 1 && !single)
              HTag(label: l10n.bookingServiceCount(state.lineIndex + 1, count)),
          ],
        ),
        // With large text the tag goes under the service, not beside it.
        if (count > 1 && single) ...[
          const SizedBox(height: HoreliaSpacing.s8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HTag(
              label: l10n.bookingServiceCount(state.lineIndex + 1, count),
            ),
          ),
        ],
        if (state.notice case final notice?) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          HAlert(
            tone: HAlertTone.warning,
            lead: l10n.bookingChooseAgainLead,
            message: switch (notice) {
              BookingNotice.professionalLeft =>
                l10n.bookingProfessionalLeftNotice,
              BookingNotice.noPreferenceOff =>
                l10n.bookingNoPreferenceOffNotice,
            },
            announce: true,
          ),
        ],
        if (state.noPreferenceAllowed) ...[
          const SizedBox(height: HoreliaSpacing.s16),
          _NoPreferenceCard(
            selected: line.professional == null,
            onPressed: () => viewModel.selectProfessional(null),
          ),
        ],
        if (candidates.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s20),
          Semantics(
            header: true,
            child: Text(
              l10n.bookingChooseProfessional,
              style: HoreliaTextStyles.body.copyWith(
                color: colors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = single
                  ? constraints.maxWidth
                  : (constraints.maxWidth - HoreliaSpacing.s12) / 2;
              return Wrap(
                spacing: HoreliaSpacing.s12,
                runSpacing: HoreliaSpacing.s12,
                children: [
                  for (final professional in candidates)
                    SizedBox(
                      width: width,
                      child: _option(l10n, viewModel, professional, accent),
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _option(
    AppLocalizations l10n,
    BookingViewModel viewModel,
    Professional professional,
    Color accent,
  ) {
    final slot = professional.nextFreeSlot;
    final photo = professional.photoRef;
    return HProfessionalOption(
      photo: photo == null ? _noPhoto : imageFromRef(photo),
      ringColor: accent,
      name: professional.name,
      role: professional.role,
      nextSlot: slot == null
          ? null
          : capitalize(formatSlot(l10n, slot, nowUtc)),
      nextSlotSoon: slot != null && isToday(slot, nowUtc),
      selected: state.line.professional?.id == professional.id,
      onPressed: () => viewModel.selectProfessional(professional),
    );
  }

  /// For a professional with no photo yet: the ring stays, empty.
  static final ImageProvider _noPhoto = MemoryImage(noPhotoPng);

  /// One transparent pixel, as a PNG: the 10 bytes of its image data (IDAT)
  /// say so in their length, so every phone decodes it.
  @visibleForTesting
  static final Uint8List noPhotoPng = Uint8List.fromList(const [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
    0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
    0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
    0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
    0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
    0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
  ]);
}

class _NoPreferenceCard extends StatelessWidget {
  const _NoPreferenceCard({required this.selected, required this.onPressed});

  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HPressable(
      onPressed: onPressed,
      selected: selected,
      semanticLabel:
          '${l10n.bookingNoPreference}. ${l10n.bookingNoPreferenceHint}',
      builder: (context, states) => Container(
        padding: const EdgeInsets.all(HoreliaSpacing.s16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: HoreliaRadii.cardRadius,
          border: Border.all(
            color: selected ? colors.raspberry : colors.line,
            width: selected
                ? HoreliaSizes.strokeEmphasis
                : HoreliaSizes.strokeHairline,
          ),
          boxShadow: HoreliaShadows.soft,
        ),
        child: Row(
          spacing: HoreliaSpacing.s14,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colors.babyPink,
                shape: BoxShape.circle,
              ),
              child: Icon(
                HoreliaIcons.team,
                size: HoreliaSizes.iconLg,
                color: colors.plum,
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.bookingNoPreference,
                    style: HoreliaTextStyles.bodyLg.copyWith(
                      color: colors.plum,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    l10n.bookingNoPreferenceHint,
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                ],
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? colors.raspberry : colors.surface,
                shape: BoxShape.circle,
                border: selected
                    ? null
                    : Border.all(
                        color: colors.taupe,
                        width: HoreliaSizes.strokeEmphasis,
                      ),
              ),
              child: selected
                  ? Icon(HoreliaIcons.selected, size: 14, color: colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// The footer of "Com quem?": the service, who was chosen and "Continuar".
class ProfessionalFooter extends StatelessWidget {
  const ProfessionalFooter({required this.state, super.key});

  final BookingReady state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final professional = state.line.professional;
    return BookingFooter(
      caption: state.line.choice.service.name,
      title: professional == null
          ? (state.noPreferenceAllowed
                ? l10n.bookingWithNoPreference
                : l10n.bookingChooseProfessional)
          : l10n.bookingWith(professional.name),
      button: HButton.primary(
        label: l10n.bookingContinue,
        expand: HoreliaTextScale.isLarge(context),
        // Someone has to be chosen when the place turned "sem preferência"
        // off.
        onPressed: state.lineChosen
            ? context.read<BookingViewModel>().next
            : null,
      ),
    );
  }
}

/// A footer with what was chosen so far on the left and the button on the
/// right; one under the other with large text.
class BookingFooter extends StatelessWidget {
  const BookingFooter({
    required this.title,
    required this.caption,
    required this.button,
    this.captionFirst = true,
    super.key,
  });

  final String title;
  final String caption;
  final Widget button;

  /// The small line above the strong one, as on "Com quem?"; under it, as
  /// on "Quando fica bom?".
  final bool captionFirst;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final large = HoreliaTextScale.isLarge(context);
    final strong = Text(
      title,
      style: HoreliaTextStyles.bodyLg.copyWith(
        color: colors.plum,
        fontWeight: FontWeight.w600,
      ),
    );
    final small = Text(
      caption,
      style: HoreliaTextStyles.body.copyWith(color: colors.muted),
    );
    final summary = Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: captionFirst ? [small, strong] : [strong, small],
      ),
    );
    return HActionBar(
      children: large
          ? [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s8,
                  children: [summary, button],
                ),
              ),
            ]
          : [
              Expanded(child: summary),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 200),
                child: button,
              ),
            ],
    );
  }
}
