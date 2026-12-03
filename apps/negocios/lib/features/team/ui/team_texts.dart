import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// One line for a refusal of the team (contracts/rpc.md): the codes of the
/// team first, then the common ones of the salon (rule 17: the database
/// decides, the screen only says why).
String teamRefusalLine(AppLocalizations l10n, AppFailure failure) {
  if (failure is ConflictFailure) {
    final line = switch (failure.code) {
      ConflictCodes.staffLimitReached => l10n.teamRefusalLimit,
      ConflictCodes.invalidDisplayName => l10n.teamRefusalDisplayName,
      ConflictCodes.accountAlreadyLinked => l10n.teamRefusalAlreadyLinked,
      ConflictCodes.staffInactive => l10n.staffInactiveRefusal,
      ConflictCodes.staffMemberActive => l10n.teamRefusalStillActive,
      ConflictCodes.invalidTimeRange ||
      ConflictCodes.invalidWeekday => l10n.staffScheduleInverted,
      ConflictCodes.hoursOverlap => l10n.staffScheduleOverlap,
      ConflictCodes.workScheduleOutsideBusinessHours =>
        l10n.staffScheduleOutside,
      _ => null,
    };
    if (line != null) return line;
  }
  return salonRefusalLine(l10n, failure);
}

/// "AP" for "Ana Paula", "JU" for "Juliana": the circle without a photo.
String staffInitials(String name) {
  final words = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();
  if (words.isEmpty) return '';
  if (words.length == 1) {
    final word = words.first;
    return (word.length < 2 ? word : word.substring(0, 2)).toUpperCase();
  }
  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}

/// "Domingo", "Segunda", ... for the database's weekday (0 = Sunday).
String weekdayLabel(AppLocalizations l10n, int weekday) {
  final name = l10n.weekdayName('d${weekday == 0 ? 7 : weekday}');
  return name.isEmpty ? name : '${name[0].toUpperCase()}${name.substring(1)}';
}

/// "horário de Brasília", or the IANA name of another zone: always written
/// beside the hours (R15).
String zoneLabel(AppLocalizations l10n, EstablishmentTimeZone zone) =>
    zone.name == 'America/Sao_Paulo' ? l10n.staffZoneBrasilia : zone.name;

/// "Seu plano Flor permite 3 profissionais ativas." and what to do next.
({String lead, String message}) planLimitTexts(
  AppLocalizations l10n,
  PlanUsage plan,
) {
  final next = plan.next;
  return (
    lead: l10n.teamLimitLead(plan.name, plan.maxActiveStaff ?? 0),
    message: next == null
        ? l10n.teamLimitNoNext
        : l10n.teamLimitMessage(next.name, next.maxActiveStaff),
  );
}
