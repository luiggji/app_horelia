import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';

import '../../helpers/test_app.dart';

void main() {
  test('every refusal of spec 009 has its own line', () {
    const codes = [
      ConflictCodes.establishmentClosed,
      ConflictCodes.accountDeleted,
      ConflictCodes.invalidChange,
      ConflictCodes.staffMemberInactive,
      ConflictCodes.staffMemberActive,
      ConflictCodes.invalidServiceName,
      ConflictCodes.serviceNameTaken,
      ConflictCodes.priceRequired,
      ConflictCodes.priceNotAllowed,
      ConflictCodes.invalidPrice,
      ConflictCodes.invalidDuration,
      ConflictCodes.variantsTooFew,
      ConflictCodes.variantsNotAllowed,
      ConflictCodes.variantIncomplete,
      ConflictCodes.addonsNotAllowed,
      ConflictCodes.tooManyItems,
      ConflictCodes.textTooLong,
      ConflictCodes.vetoedTerm,
      ConflictCodes.serviceTypeInactive,
      ConflictCodes.invalidBuffer,
      ConflictCodes.invalidMaintenanceCycle,
      ConflictCodes.serviceDeleted,
      ConflictCodes.takenDown,
      ConflictCodes.invalidStatusTransition,
      ConflictCodes.invalidOrder,
      ConflictCodes.staffServiceMismatch,
      ConflictCodes.agendaConflict,
    ];
    final lines = {
      for (final code in codes)
        salonRefusalLine(l10n, ConflictFailure(code: code)),
    };
    expect(lines, hasLength(codes.length));
    expect(lines, isNot(contains(l10n.errorGenericMessage)));
  });

  test('anything else falls back to the general line', () {
    expect(
      salonRefusalLine(l10n, const ConflictFailure(code: 'unknown')),
      l10n.errorGenericMessage,
    );
    expect(
      salonRefusalLine(l10n, const NetworkFailure()),
      l10n.errorOfflineMessage,
    );
  });
}
