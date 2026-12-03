import 'package:horelia_negocios/features/booking_rules/domain/entities/booking_rules.dart';

/// The answer of `get_booking_rules` (fixture of the database, spec 009).
const Map<String, Object?> bookingRulesAnswer = {
  'rules': {
    'horizon_days': 60,
    'free_cancel_hours': 24,
    'slot_step_minutes': 30,
    'min_advance_minutes': 120,
    'no_preference_enabled': true,
    'late_tolerance_minutes': 15,
    'max_future_bookings_per_client': 3,
  },
  'limits': {
    'horizon_days': [1, 365],
    'free_cancel_hours': [0, 168],
    'slot_step_minutes': [5, 120],
    'min_advance_minutes': [0, 1440],
    'late_tolerance_minutes': [0, 120],
    'max_future_bookings_per_client': [1, 20],
  },
  'can_edit': true,
  'defaults': {
    'horizon_days': 60,
    'free_cancel_hours': 24,
    'slot_step_minutes': 30,
    'min_advance_minutes': 30,
    'no_preference_enabled': true,
    'late_tolerance_minutes': 15,
    'max_future_bookings_per_client': 3,
  },
};

const BookingRuleValues defaultRules = BookingRuleValues(
  minAdvanceMinutes: 30,
  horizonDays: 60,
  slotStepMinutes: 30,
  freeCancelHours: 24,
  lateToleranceMinutes: 15,
  maxFutureBookingsPerClient: 3,
  noPreferenceEnabled: true,
);

/// The rules of a salon: two hours of advance, the rest at the defaults.
BookingRules bookingRules({bool canEdit = true}) => BookingRules(
  canEdit: canEdit,
  values: defaultRules.withNumber(BookingRule.minAdvance, 120),
  defaults: defaultRules,
  limits: const {
    BookingRule.minAdvance: RuleRange(0, 1440),
    BookingRule.horizon: RuleRange(1, 365),
    BookingRule.slotStep: RuleRange(5, 120),
    BookingRule.freeCancel: RuleRange(0, 168),
    BookingRule.lateTolerance: RuleRange(0, 120),
    BookingRule.maxFutureBookings: RuleRange(1, 20),
  },
);
