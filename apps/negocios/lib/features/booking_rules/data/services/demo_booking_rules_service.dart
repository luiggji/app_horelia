import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/booking_rules_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The rules of the demonstration, answered as the functions of
/// contracts/rpc.md, in memory: Studio Bela Flor (the owner edits), Espaço
/// Dália (a professional: only to consult) and Salão Primavera (closed).
class DemoBookingRulesService implements BookingRulesService {
  static const Map<String, (int, int)> _limits = {
    'min_advance_minutes': (0, 1440),
    'horizon_days': (1, 365),
    'slot_step_minutes': (5, 120),
    'free_cancel_hours': (0, 168),
    'late_tolerance_minutes': (0, 120),
    'max_future_bookings_per_client': (1, 20),
  };

  static const Map<String, Object> _defaults = {
    'min_advance_minutes': 30,
    'horizon_days': 60,
    'slot_step_minutes': 30,
    'free_cancel_hours': 24,
    'late_tolerance_minutes': 15,
    'max_future_bookings_per_client': 3,
    'no_preference_enabled': true,
  };

  final Map<String, Map<String, Object>> _rules = {
    DemoIds.belaFlor: {..._defaults, 'min_advance_minutes': 120},
    DemoIds.dalia: {..._defaults, 'free_cancel_hours': 48},
    DemoIds.primavera: {..._defaults},
  };

  static Never _refuse(
    String code, {
    String? detail,
    String sqlState = 'P0001',
  }) =>
      throw PostgrestException(message: code, code: sqlState, details: detail);

  Map<String, Object> _of(String establishmentId) =>
      _rules[establishmentId] ?? _refuse('not_found', sqlState: 'P0002');

  @override
  Future<Object?> getBookingRules(String establishmentId) async => {
    'can_edit': establishmentId == DemoIds.belaFlor,
    'rules': {..._of(establishmentId)},
    'defaults': _defaults,
    'limits': {
      for (final MapEntry(:key, value: (min, max)) in _limits.entries)
        key: [min, max],
    },
  };

  @override
  Future<Object?> updateBookingRules(
    String establishmentId,
    Map<String, Object> rules,
  ) async {
    final current = _of(establishmentId);
    if (establishmentId != DemoIds.belaFlor) {
      _refuse('forbidden', sqlState: '42501');
    }
    final next = {...current};
    for (final MapEntry(:key, :value) in rules.entries) {
      if (key == 'no_preference_enabled') {
        if (value is! bool) _refuse('invalid_booking_rule', detail: key);
        next[key] = value;
        continue;
      }
      final range = _limits[key];
      if (range == null ||
          value is! int ||
          value < range.$1 ||
          value > range.$2) {
        _refuse('invalid_booking_rule', detail: key);
      }
      next[key] = value;
    }
    _rules[establishmentId] = next;
    return {...next};
  }
}
