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
  message: failure is NetworkFailure ? l10n.errorOfflineMessage : message,
  announce: true,
);
