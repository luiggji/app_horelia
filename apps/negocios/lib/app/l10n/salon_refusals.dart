import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// One line for a refusal of the salon's catalog, team and hours (spec 009,
/// contracts/rpc.md and data-model.md 3.1): the database decides, the
/// screen only says why (rule 17). Anything not listed falls back to
/// [failureLine].
String salonRefusalLine(AppLocalizations l10n, AppFailure failure) {
  if (failure is! ConflictFailure) return failureLine(l10n, failure);
  return switch (failure.code) {
    ConflictCodes.establishmentClosed => l10n.refusalEstablishmentClosed,
    ConflictCodes.accountDeleted => l10n.refusalAccountDeleted,
    ConflictCodes.invalidChange => l10n.refusalInvalidChange,
    ConflictCodes.staffMemberInactive => l10n.refusalStaffMemberInactive,
    ConflictCodes.staffMemberActive => l10n.refusalStaffMemberActive,
    ConflictCodes.invalidServiceName => l10n.refusalInvalidServiceName,
    ConflictCodes.serviceNameTaken => l10n.refusalServiceNameTaken,
    ConflictCodes.priceRequired => l10n.refusalPriceRequired,
    ConflictCodes.priceNotAllowed => l10n.refusalPriceNotAllowed,
    ConflictCodes.invalidPrice => l10n.refusalInvalidPrice,
    ConflictCodes.invalidDuration => l10n.refusalInvalidDuration,
    ConflictCodes.variantsTooFew => l10n.refusalVariantsTooFew,
    ConflictCodes.variantsNotAllowed => l10n.refusalVariantsNotAllowed,
    ConflictCodes.variantIncomplete => l10n.refusalVariantIncomplete,
    ConflictCodes.addonsNotAllowed => l10n.refusalAddonsNotAllowed,
    ConflictCodes.tooManyItems => l10n.refusalTooManyItems,
    ConflictCodes.textTooLong => l10n.refusalTextTooLong,
    ConflictCodes.vetoedTerm => l10n.refusalVetoedTerm,
    ConflictCodes.serviceTypeInactive => l10n.refusalServiceTypeInactive,
    ConflictCodes.invalidBuffer => l10n.refusalInvalidBuffer,
    ConflictCodes.invalidMaintenanceCycle =>
      l10n.refusalInvalidMaintenanceCycle,
    ConflictCodes.serviceDeleted => l10n.refusalServiceDeleted,
    ConflictCodes.takenDown => l10n.refusalTakenDown,
    ConflictCodes.invalidStatusTransition =>
      l10n.refusalInvalidStatusTransition,
    ConflictCodes.invalidOrder => l10n.refusalInvalidOrder,
    ConflictCodes.staffServiceMismatch => l10n.refusalStaffServiceMismatch,
    ConflictCodes.agendaConflict => l10n.agendaConflictRefusal,
    _ => failureLine(l10n, failure),
  };
}
