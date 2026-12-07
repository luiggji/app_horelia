import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:meta/meta.dart';

/// The groups of the required items, as the database groups the keys of
/// `missing_requirements` (spec 010, data-model, migration 4).
enum RequirementGroup { registration, catalog, hours, identity }

/// A required item for the review: one key of `missing_requirements`
/// (`name`, `document`, `address`, `location`, `whatsapp`,
/// `contact_email`, `timezone`, `service`, `business_hours`, `cover`,
/// `accent_color`) and whether it is done.
@immutable
class Requirement {
  const Requirement({
    required this.group,
    required this.key,
    required this.done,
  });

  final RequirementGroup group;
  final String key;
  final bool done;

  @override
  bool operator ==(Object other) =>
      other is Requirement &&
      other.group == group &&
      other.key == key &&
      other.done == done;

  @override
  int get hashCode => Object.hash(group, key, done);
}

/// The recommended items: they never hold the submission (FR-010).
enum RecommendedItem { inviteTeam, webNotifications, install, agendaRules }

/// A recommended item: done (computed by the database) or skipped by her.
@immutable
class Recommendation {
  const Recommendation({
    required this.item,
    this.done = false,
    this.skipped = false,
  });

  final RecommendedItem item;
  final bool done;
  final bool skipped;

  @override
  bool operator ==(Object other) =>
      other is Recommendation &&
      other.item == item &&
      other.done == done &&
      other.skipped == skipped;

  @override
  int get hashCode => Object.hash(item, done, skipped);
}

/// The first steps of a salon (`get_onboarding_state`). The owner gets
/// everything; the management and the professional get only [status]
/// ([full] false, FR-013).
@immutable
class OnboardingState {
  const OnboardingState({
    required this.status,
    this.full = true,
    this.required = const [],
    this.recommended = const [],
    this.returnReason,
    this.submittedAt,
    this.approvedAt,
    this.listed = false,
  });

  final EstablishmentStatus status;

  /// Whether the whole list came (the owner).
  final bool full;
  final List<Requirement> required;
  final List<Recommendation> recommended;

  /// The last reason Horélia gave when it returned the salon.
  final String? returnReason;
  final DateTime? submittedAt;
  final DateTime? approvedAt;

  /// "Aparecer na busca".
  final bool listed;

  /// Keys Horélia completes during the review, never hers to do: the
  /// point on the map (P1-A). They never hold "Enviar".
  static const Set<String> doneByHorelia = {'location'};

  List<Requirement> get _hers => [
    for (final item in required)
      if (!doneByHorelia.contains(item.key)) item,
  ];

  /// Every required item of hers is done: "Enviar" turns on.
  bool get ready => _hers.isNotEmpty && _hers.every((item) => item.done);

  /// The keys of hers still missing.
  List<String> get missing => [
    for (final item in _hers)
      if (!item.done) item.key,
  ];

  /// Whether [key] is done; a key the database did not send counts as done.
  bool isDone(String key) {
    for (final item in required) {
      if (item.key == key) return item.done;
    }
    return true;
  }

  /// The keys of an `establishment_incomplete` refusal, sent as its
  /// detail (`document,address` or a JSON list).
  static List<String> missingOf(String? detail) {
    if (detail == null) return const [];
    return [
      for (final part in detail.split(RegExp(r'[,\[\]"\s]+')))
        if (part.isNotEmpty) part,
    ];
  }

  /// Back in draft with a reason from Horélia.
  bool get returned =>
      status == EstablishmentStatus.draft && returnReason != null;

  @override
  bool operator ==(Object other) =>
      other is OnboardingState &&
      other.status == status &&
      other.full == full &&
      _same(other.required, required) &&
      _same(other.recommended, recommended) &&
      other.returnReason == returnReason &&
      other.submittedAt == submittedAt &&
      other.approvedAt == approvedAt &&
      other.listed == listed;

  @override
  int get hashCode => Object.hash(
    status,
    full,
    Object.hashAll(required),
    Object.hashAll(recommended),
    returnReason,
    submittedAt,
    approvedAt,
    listed,
  );

  static bool _same(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
