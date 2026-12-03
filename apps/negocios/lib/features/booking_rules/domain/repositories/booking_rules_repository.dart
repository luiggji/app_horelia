import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';

/// The booking rules of a salon (spec 009, US-094; contracts/rpc.md).
abstract interface class BookingRulesRepository {
  /// The rules, the defaults and the limits (`get_booking_rules`). Without
  /// a tie to the salon: `NotFoundFailure`.
  Future<Result<BookingRules>> load(String establishmentId);

  /// Saves only [rules] of [values] (`update_booking_rules`), so the
  /// history of the salon records just what changed (FR-034); returns the
  /// rules as saved. A value out of range: `ConflictFailure` with the code
  /// `invalid_booking_rule` and, in `detail`, the database name of the rule.
  Future<Result<BookingRuleValues>> save(
    String establishmentId,
    BookingRuleValues values,
    Iterable<BookingRule> rules,
  );
}
