import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/my_review.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The logo of the place of an appointment: its image, or its initials in
/// the color it chose (DS-02).
Widget appointmentPlaceLogo(AppointmentPlace place, {double size = 44}) {
  final logo = place.logoRef;
  return HSalonLogo(
    initials: place.initials,
    accent: Color(place.accentColor),
    size: size,
    image: logo == null ? null : imageFromRef(logo),
  );
}

/// The words of a status, the same on every screen (DS-06). A visit that
/// happened has none.
String? appointmentStatusText(
  AppLocalizations l10n,
  AppointmentStatus status,
) => switch (status) {
  AppointmentStatus.confirmed => l10n.statusConfirmed,
  AppointmentStatus.attendanceConfirmed => l10n.appointmentStatusAttendance,
  AppointmentStatus.cancelledByClient => l10n.appointmentStatusCancelledByYou,
  AppointmentStatus.cancelledByEstablishment =>
    l10n.appointmentStatusCancelledByPlace,
  AppointmentStatus.noShow => l10n.appointmentStatusNoShow,
  AppointmentStatus.awaitingClose => l10n.appointmentStatusAwaitingClose,
  AppointmentStatus.completed => null,
};

/// The tag of a status: green once confirmed and neutral when cancelled (it
/// is the past, not an alert).
HTag? appointmentStatusTag(AppLocalizations l10n, AppointmentStatus status) {
  final label = appointmentStatusText(l10n, status);
  if (label == null) return null;
  return switch (status) {
    AppointmentStatus.confirmed || AppointmentStatus.attendanceConfirmed =>
      HTag(label: label, tone: HTagTone.success, icon: HoreliaIcons.selected),
    // Waiting for the place to close the visit (DS-06, amber).
    AppointmentStatus.awaitingClose => HTag(
      label: label,
      tone: HTagTone.warning,
    ),
    _ => HTag(label: label, tone: HTagTone.neutral),
  };
}

/// The discreet tag of an appointment the salon booked or moved for her
/// (spec 008, FR-025); null for one she booked. The rest of the appointment
/// is the same as any other.
HTag? appointmentBySalonTag(AppLocalizations l10n, Appointment appointment) =>
    appointment.bookedByEstablishment
    ? HTag(label: l10n.appointmentBySalon)
    : null;

/// The tags of a card side by side, wrapping when the text is large; null
/// when there is none.
Widget? appointmentTags(List<Widget?> tags) {
  final shown = [...tags.nonNulls];
  if (shown.isEmpty) return null;
  if (shown.length == 1) return shown.single;
  return Wrap(
    spacing: HoreliaSpacing.s6,
    runSpacing: HoreliaSpacing.s4,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: shown,
  );
}

/// A notice that an action did not work, read aloud: what failed in [lead]
/// and what to do in [message]. Without a connection, it says so instead.
Widget actionFailureNotice(
  AppLocalizations l10n,
  AppFailure failure, {
  required String lead,
  required String message,
}) => HAlert(
  tone: HAlertTone.error,
  lead: failure is NetworkFailure ? '${l10n.errorOfflineTitle}.' : lead,
  message: switch (failure) {
    NetworkFailure() => l10n.errorOfflineMessage,
    // A month or day the agenda does not know (spec 005).
    ConflictFailure(code: ConflictCodes.invalidPeriod) =>
      l10n.invalidPeriodMessage,
    _ => message,
  },
  announce: true,
);

/// What she pays at the place, as the catalog writes it (spec 005): "a
/// partir de" when a price varies, "+ sob avaliação" when the salon prices
/// a service after seeing her, "Sob avaliação" when that is all there is.
String formatAppointmentTotal(AppLocalizations l10n, Appointment appointment) {
  final total = appointment.total;
  if (appointment.hasPriceOnRequest) {
    return total == Money.zero
        ? l10n.servicePriceOnRequest
        : l10n.appointmentTotalPlusOnRequest(total.format());
  }
  return appointment.hasPriceFrom
      ? l10n.appointmentTotalFrom(total.format())
      : total.format();
}

/// The line under a service on the ticket: who attends and the add-ons
/// she chose ("Ana Paula · + Hidratação"); null when there is neither.
String? appointmentServiceDetail(
  AppLocalizations l10n,
  AppointmentService service,
) {
  final parts = [
    ?service.professionalName,
    if (service.addOnNames.isNotEmpty)
      l10n.appointmentAddOns(formatList(service.addOnNames, l10n.listAnd)),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// What the card of a past visit says of her review (CLI-40; spec 007,
/// FR-020): "Você avaliou" with the rating, the review that replaced it, or
/// why it was taken down. Nothing without a review, and nothing for a visit
/// the place marked as missed. [compact] (the card) keeps the reason of a
/// review taken down to 3 lines; the detail shows it whole, in a row.
Widget? appointmentReviewNote(
  AppLocalizations l10n,
  HoreliaColors colors,
  Appointment appointment, {
  bool compact = true,
}) {
  final review = appointment.review;
  final muted = HoreliaTextStyles.body.copyWith(color: colors.muted);
  switch (review?.status) {
    // The longer notes share the footer of the card with "Agendar de
    // novo", so they wrap; the card keeps the reason to 3 lines.
    case MyReviewStatus.replaced:
      return Flexible(
        child: Text(
          l10n.reviewReplaced(switch (review!.replacedByPublishedAt) {
            final at? => formatShortDate(l10n, at),
            null => '',
          }),
          style: muted,
          textAlign: compact ? TextAlign.end : TextAlign.center,
        ),
      );
    case MyReviewStatus.takenDown:
      return Flexible(
        child: Text(
          l10n.reviewTakenDown(review!.takenDownReason ?? ''),
          style: muted,
          textAlign: compact ? TextAlign.end : TextAlign.center,
          maxLines: compact ? 3 : null,
          overflow: compact ? TextOverflow.ellipsis : null,
        ),
      );
    case MyReviewStatus.cancelledNoShow:
      return null;
    case MyReviewStatus.published:
    case null:
      final rating = review?.rating ?? appointment.rating;
      if (rating == null) return null;
      return Semantics(
        container: true,
        label: l10n.appointmentReviewedLabel(rating),
        excludeSemantics: true,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s6,
          children: [
            Text(l10n.reviewYouRated, style: muted),
            Icon(
              HoreliaIcons.rating,
              size: HoreliaSizes.iconSm,
              color: colors.raspberry,
            ),
            Text(
              '$rating',
              style: HoreliaTextStyles.body.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
  }
}
