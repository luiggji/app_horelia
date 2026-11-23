import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The logo of the place of an appointment: its image, or its initials in
/// the color it chose (DS-02).
Widget appointmentPlaceLogo(AppointmentPlace place, {double size = 44}) {
  final logo = place.logoRef;
  return HPlaceMonogram(
    initials: place.initials,
    color: Color(place.accentColor),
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
  AppointmentStatus.pending => l10n.appointmentStatusWaiting,
  AppointmentStatus.confirmed => l10n.statusConfirmed,
  AppointmentStatus.attendanceConfirmed => l10n.appointmentStatusAttendance,
  AppointmentStatus.cancelledByClient => l10n.appointmentStatusCancelledByYou,
  AppointmentStatus.completed => null,
};

/// The tag of a status: amber while the place has not answered, green once
/// confirmed and neutral when cancelled (it is the past, not an alert).
HTag? appointmentStatusTag(AppLocalizations l10n, AppointmentStatus status) {
  final label = appointmentStatusText(l10n, status);
  if (label == null) return null;
  return switch (status) {
    AppointmentStatus.pending => HTag(
      label: label,
      tone: HTagTone.warning,
      icon: HoreliaIcons.time,
    ),
    AppointmentStatus.confirmed || AppointmentStatus.attendanceConfirmed =>
      HTag(label: label, tone: HTagTone.success, icon: HoreliaIcons.selected),
    _ => HTag(label: label, tone: HTagTone.neutral),
  };
}

/// A notice that an action did not work, read aloud: what failed in [lead]
/// and what to do in [message]. Without a connection, it says so instead.
Widget actionFailureNotice(
  AppLocalizations l10n,
  AppFailure failure, {
  required String lead,
  required String message,
}) => HStatusNotice(
  tone: HNoticeTone.error,
  lead: failure is NetworkFailure ? '${l10n.errorOfflineTitle}.' : lead,
  message: failure is NetworkFailure ? l10n.errorOfflineMessage : message,
  announce: true,
);

/// Whether the device font is enlarged enough for two actions side by side
/// to break their words: the bars at the bottom then stack them.
bool usesLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 16 * 1.3;

/// The quick notice of DS-06: a strip in ink above the bottom bar that goes
/// away by itself in 4 seconds. Only to confirm something small.
void showQuickMessage(BuildContext context, String message) {
  final colors = HoreliaColors.of(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: HoreliaTextStyles.body.copyWith(color: colors.white),
        ),
        backgroundColor: colors.ink,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardRadius,
        ),
        margin: const EdgeInsets.all(HoreliaSpacing.s16),
      ),
    );
}
