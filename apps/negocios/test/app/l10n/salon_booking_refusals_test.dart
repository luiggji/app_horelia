import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';

import '../../helpers/test_app.dart';

// Spec 008, T057 (FR-032): every refusal of booking and of the client record
// has its own line.
void main() {
  test('every new refusal of spec 008 has its own line', () {
    const codes = [
      ConflictCodes.outsideHours,
      ConflictCodes.startInPast,
      ConflictCodes.invalidLocalTime,
      ConflictCodes.professionalRequired,
      ConflictCodes.clientOverlap,
      ConflictCodes.clientUnavailable,
      ConflictCodes.phoneInUse,
      ConflictCodes.invalidClientName,
      ConflictCodes.invalidPhone,
      ConflictCodes.noteTooLong,
      ConflictCodes.noteChanged,
      ConflictCodes.clientHasAccount,
      ConflictCodes.mergeNotSuggested,
      ConflictCodes.mergeRequestOpen,
      ConflictCodes.mergeRequestTooSoon,
      ConflictCodes.slotUnavailable,
      ConflictCodes.serviceUnavailable,
      ConflictCodes.invalidServiceChoice,
      ConflictCodes.professionalUnavailable,
      ConflictCodes.invalidPeriod,
      ConflictCodes.invalidAppointmentStatus,
      ConflictCodes.agendaConflict,
    ];
    final lines = {
      for (final code in codes)
        salonBookingRefusalLine(l10n, ConflictFailure(code: code)),
    };
    expect(lines, hasLength(codes.length));
    expect(lines, isNot(contains(l10n.errorGenericMessage)));
  });

  test('anything else falls back to the general line', () {
    expect(
      salonBookingRefusalLine(l10n, const ConflictFailure(code: 'unknown')),
      l10n.errorGenericMessage,
    );
    expect(
      salonBookingRefusalLine(l10n, const NetworkFailure()),
      l10n.errorOfflineMessage,
    );
    expect(
      salonBookingRefusalLine(
        l10n,
        const ConflictFailure(code: ConflictCodes.establishmentUnavailable),
      ),
      l10n.readOnlyAction,
    );
  });
}
