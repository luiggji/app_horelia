import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `get_salon_summary` (spec 010).
abstract interface class SummaryService {
  Future<Object?> get(String establishmentId, int year, int month);
}

/// [SummaryService] on Supabase.
class SupabaseSummaryService implements SummaryService {
  SupabaseSummaryService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> get(String establishmentId, int year, int month) =>
      _client.rpc<Object?>(
        'get_salon_summary',
        params: {
          'p_establishment_id': establishmentId,
          'p_year': year,
          'p_month': month,
        },
      );
}

/// The summary of the demonstration: Studio Bela Flor in its trial, with
/// the numbers of the board NGW-36; another salon is refused.
class DemoSummaryService implements SummaryService {
  DemoSummaryService({this._clock = const SystemClock()});

  final Clock _clock;

  @override
  Future<Object?> get(String establishmentId, int year, int month) async {
    if (establishmentId != DemoIds.belaFlor) {
      throw const PostgrestException(message: 'forbidden', code: '42501');
    }
    if (month < 1 || month > 12 || year < 2026) {
      throw const PostgrestException(message: 'invalid_month', code: 'P0001');
    }
    final now = _clock.nowUtc();
    final ends = DateTime.utc(2026, 12, 31);
    final daysLeft = ends.difference(
      DateTime.utc(now.year, now.month, now.day),
    );
    final current = year == now.year && month == now.month;
    return {
      'plan': {'code': 'flor', 'name': 'Flor', 'max_active_staff': 3},
      'active_staff': 4,
      'over_limit': false,
      'trial': {
        'starts_on': '2026-12-01',
        'activated': false,
        'days_left': daysLeft.inDays,
        'ends_on': '2026-12-31',
        'ending_soon': daysLeft.inDays <= 7,
        'ended': daysLeft.inDays < 0,
      },
      'metrics': current
          ? {
              'booked': 40,
              'completed': 22,
              'no_show': 2,
              'cancelled_by_client': 5,
              'cancelled_late': 2,
              'cancelled_by_establishment': 1,
              'no_show_rate': 2 / 24,
              'late_cancel_rate': 2 / 40,
            }
          : {
              'booked': 0,
              'completed': 0,
              'no_show': 0,
              'cancelled_by_client': 0,
              'cancelled_late': 0,
              'cancelled_by_establishment': 0,
              'no_show_rate': null,
              'late_cancel_rate': null,
            },
    };
  }
}
