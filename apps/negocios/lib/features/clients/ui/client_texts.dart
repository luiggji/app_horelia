import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The words of a situation in the history of a record.
String clientStatusLabel(AppLocalizations l10n, AppointmentStatus status) =>
    switch (status) {
      AppointmentStatus.confirmed ||
      AppointmentStatus.attendanceConfirmed => l10n.statusConfirmed,
      AppointmentStatus.completed => l10n.statusCompleted,
      AppointmentStatus.noShow => l10n.statusNoShow,
      AppointmentStatus.cancelledByClient => l10n.statusCancelledByClient,
      AppointmentStatus.cancelledByEstablishment =>
        l10n.statusCancelledByEstablishment,
    };

/// The tone of that situation: green while open, neutral after.
HTagTone clientStatusTone(AppointmentStatus status) =>
    status.isOpen ? HTagTone.success : HTagTone.neutral;
