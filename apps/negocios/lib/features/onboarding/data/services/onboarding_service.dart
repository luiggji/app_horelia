import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Wraps `get_onboarding_state`, `skip_onboarding_item` and
/// `submit_establishment_for_review` (spec 010, contracts/rpc.md).
abstract interface class OnboardingService {
  Future<Object?> state(String establishmentId);

  Future<Object?> skip(
    String establishmentId,
    String item, {
    required bool skip,
  });

  Future<Object?> submit(String establishmentId);
}

/// [OnboardingService] on Supabase.
class SupabaseOnboardingService implements OnboardingService {
  SupabaseOnboardingService(this._client);

  final SupabaseClient _client;

  @override
  Future<Object?> state(String establishmentId) => _client.rpc<Object?>(
    'get_onboarding_state',
    params: {'p_establishment_id': establishmentId},
  );

  @override
  Future<Object?> skip(
    String establishmentId,
    String item, {
    required bool skip,
  }) => _client.rpc<Object?>(
    'skip_onboarding_item',
    params: {
      'p_establishment_id': establishmentId,
      'p_item': item,
      'p_skip': skip,
    },
  );

  @override
  Future<Object?> submit(String establishmentId) => _client.rpc<Object?>(
    'submit_establishment_for_review',
    params: {'p_establishment_id': establishmentId},
  );
}

/// The first steps of the demonstration (Clínica Lírio in draft), answered
/// as `get_onboarding_state`: three items missing until the owner fills
/// the registration ([fillRegistration]); submitting moves it to review.
class DemoOnboardingService implements OnboardingService {
  DemoOnboardingService({this._clock = const SystemClock()});

  final Clock _clock;
  final Set<String> _skipped = {};
  bool _registered = false;
  DateTime? _submittedAt;

  /// The demonstration of saving the registration: name, document and
  /// address are done.
  void fillRegistration() => _registered = true;

  Map<String, Object?> _item(String key, {bool done = true}) => {
    'key': key,
    'done': done,
  };

  @override
  Future<Object?> state(String establishmentId) async {
    // Studio Bela Flor is on the air; the team of the other salons gets
    // only the situation (FR-013).
    if (establishmentId == DemoIds.belaFlor) {
      return {
        'status': 'approved',
        'required': <String, Object?>{},
        'recommended': <Object?>[],
        'approved_at': '2026-12-01T12:00:00Z',
        'listed': true,
      };
    }
    if (establishmentId != DemoIds.lirio) return {'status': 'approved'};
    return _draft();
  }

  Map<String, Object?> _draft() => {
    'status': _submittedAt == null ? 'draft' : 'pending_review',
    'required': {
      'registration': [
        _item('name'),
        _item('document', done: _registered),
        _item('whatsapp'),
        _item('contact_email'),
        _item('timezone'),
        _item('address', done: _registered),
        _item('location'),
      ],
      'catalog': [_item('service')],
      'hours': [_item('business_hours')],
      'identity': [_item('cover', done: _registered), _item('accent_color')],
    },
    'recommended': [
      for (final item in [
        'invite_team',
        'web_notifications',
        'install',
        'agenda_rules',
      ])
        {'item': item, 'done': false, 'skipped': _skipped.contains(item)},
    ],
    'return_reason': null,
    'submitted_at': _submittedAt?.toIso8601String(),
    'approved_at': null,
    'listed': false,
  };

  @override
  Future<Object?> skip(
    String establishmentId,
    String item, {
    required bool skip,
  }) async {
    if (skip) {
      _skipped.add(item);
    } else {
      _skipped.remove(item);
    }
    return null;
  }

  @override
  Future<Object?> submit(String establishmentId) async {
    if (!_registered) {
      throw const PostgrestException(
        message: 'establishment_incomplete',
        code: 'P0001',
        details: 'document,address,cover',
      );
    }
    _submittedAt = _clock.nowUtc();
    return null;
  }
}
