import 'package:horelia_negocios/features/access/data/mappers/establishments_mapper.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';

/// Reads `get_onboarding_state` (spec 010, migration M4 and its follow-up):
/// `{status, required: {registration: [{key, done}], catalog, hours,
/// identity}, missing, required_done, required_total, recommended: [{item,
/// done, skipped}], has_location, return_reason, submitted_at,
/// approved_at, listed}`; the team gets only `status`. The point on the
/// map is not a required item (P1-A): `has_location` only informs.
abstract final class OnboardingMapper {
  static OnboardingState fromJson(Object? json) {
    final map = _map(json);
    final status = EstablishmentsMapper.statusOf(map['status']);
    final required = map['required'];
    if (required is! Map) return OnboardingState(status: status, full: false);
    return OnboardingState(
      status: status,
      required: [
        for (final group in RequirementGroup.values)
          for (final item in _list(required[group.name]))
            if (_map(item)['key'] case final String key)
              Requirement(
                group: group,
                key: key,
                done: _map(item)['done'] == true,
              ),
      ],
      recommended: [
        for (final item in _list(map['recommended']))
          if (itemOf(_map(item)['item']) case final RecommendedItem value)
            Recommendation(
              item: value,
              done: _map(item)['done'] == true,
              skipped: _map(item)['skipped'] == true,
            ),
      ],
      returnReason: _text(map['return_reason']),
      submittedAt: _instant(map['submitted_at']),
      approvedAt: _instant(map['approved_at']),
      listed: map['listed'] == true,
      hasLocation: map['has_location'] != false,
    );
  }

  /// The recommended item named [value] in the database.
  static RecommendedItem? itemOf(Object? value) => switch (value) {
    'invite_team' => RecommendedItem.inviteTeam,
    'web_notifications' => RecommendedItem.webNotifications,
    'install' => RecommendedItem.install,
    'agenda_rules' => RecommendedItem.agendaRules,
    _ => null,
  };

  /// The name of [item] in the database.
  static String nameOf(RecommendedItem item) => switch (item) {
    RecommendedItem.inviteTeam => 'invite_team',
    RecommendedItem.webNotifications => 'web_notifications',
    RecommendedItem.install => 'install',
    RecommendedItem.agendaRules => 'agenda_rules',
  };

  static DateTime? _instant(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toUtc() : null;

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static Map<String, dynamic> _map(Object? value) =>
      value is Map ? value.cast<String, dynamic>() : const {};

  static List<Object?> _list(Object? value) =>
      value is List ? value.cast<Object?>() : const [];
}
