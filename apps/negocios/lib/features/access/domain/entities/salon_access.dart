import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:meta/meta.dart';

/// Whether the second step lets her into the salon (`get_my_access`).
enum SecondStepNeed {
  /// Done, or not asked of her role.
  ok,

  /// She has none yet and her role needs one: create it (NGW-31).
  enroll,

  /// She has one, but this browser or the last 30 days need the code.
  verify,
}

/// Whether the terms of the version in force were accepted.
enum TermsNeed {
  /// Accepted (or nothing published yet: nothing is asked).
  ok,

  /// The version in force waits for her acceptance (NGW-32).
  accept,
}

/// What the database says about her in a salon (`get_my_access`,
/// contracts/rpc.md): the screens never decide any of it (rule 17,
/// FR-017). It never refuses for these states; only a salon she is not
/// part of answers `not_found`.
@immutable
class SalonAccess {
  const SalonAccess({
    required this.role,
    required this.establishmentStatus,
    this.active = true,
    this.staffMemberId,
    this.secondStep = SecondStepNeed.ok,
    this.sessionEnded = false,
    this.clientOutdated = false,
    this.minBuild,
    this.terms = TermsNeed.ok,
    this.termsVersion,
    this.privacyVersion,
    this.changeSummary = const [],
    this.suspensionReason,
  });

  final MembershipRole role;
  final bool active;
  final String? staffMemberId;
  final SecondStepNeed secondStep;

  /// "Sair de todos os lugares" or the 8 hours of the salon computer.
  final bool sessionEnded;

  /// This build is older than the minimum the back end takes.
  final bool clientOutdated;
  final int? minBuild;
  final TermsNeed terms;

  /// The versions to accept, when [terms] asks for it.
  final String? termsVersion;
  final String? privacyVersion;

  /// What changed in the new version, one line each; empty the first time.
  final List<String> changeSummary;
  final EstablishmentStatus establishmentStatus;

  /// Why Horélia suspended the salon; only the owner receives it.
  final String? suspensionReason;

  bool get isOwner => role == MembershipRole.owner;

  @override
  bool operator ==(Object other) =>
      other is SalonAccess &&
      other.role == role &&
      other.active == active &&
      other.staffMemberId == staffMemberId &&
      other.secondStep == secondStep &&
      other.sessionEnded == sessionEnded &&
      other.clientOutdated == clientOutdated &&
      other.minBuild == minBuild &&
      other.terms == terms &&
      other.termsVersion == termsVersion &&
      other.privacyVersion == privacyVersion &&
      _sameLines(other.changeSummary, changeSummary) &&
      other.establishmentStatus == establishmentStatus &&
      other.suspensionReason == suspensionReason;

  @override
  int get hashCode => Object.hash(
    role,
    active,
    staffMemberId,
    secondStep,
    sessionEnded,
    clientOutdated,
    minBuild,
    terms,
    termsVersion,
    privacyVersion,
    Object.hashAll(changeSummary),
    establishmentStatus,
    suspensionReason,
  );

  static bool _sameLines(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
