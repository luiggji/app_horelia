import 'package:meta/meta.dart';

/// How a professional reaches Horélia Negócios (`access` of
/// `get_salon_team`; the access itself is spec 010).
enum StaffAccess {
  /// No login: the owner keeps her record.
  none,

  /// An account with an active link to the salon.
  linked,

  /// An account linked without an active link, or an account deleted.
  noAccess,
}

/// The photo of a professional, as kept in `catalog-media`, with the public
/// address of its small version when it can be built.
@immutable
class StaffPhoto {
  const StaffPhoto({required this.path, this.smallPath, this.smallUrl});

  final String path;
  final String? smallPath;
  final String? smallUrl;

  @override
  bool operator ==(Object other) =>
      other is StaffPhoto &&
      other.path == path &&
      other.smallPath == smallPath &&
      other.smallUrl == smallUrl;

  @override
  int get hashCode => Object.hash(path, smallPath, smallUrl);
}

/// A professional of the salon (`get_salon_team`, spec 009, US-091). A
/// colleague seen by a professional comes without [bio] nor portfolio.
@immutable
class StaffMember {
  const StaffMember({
    required this.id,
    required this.displayName,
    this.roleShort,
    this.roleLong,
    this.bio,
    this.active = true,
    this.position = 0,
    this.access = StaffAccess.none,
    this.isMe = false,
    this.photo,
    this.serviceIds = const [],
    this.portfolioCount,
    this.dataErasedAt,
    this.canEditProfile = false,
  });

  final String id;

  /// The name the client sees, kept even after the data is erased.
  final String displayName;

  /// "Manicure".
  final String? roleShort;

  /// "Manicure e nail designer": the specialties.
  final String? roleLong;

  /// The presentation.
  final String? bio;
  final bool active;
  final int position;
  final StaffAccess access;

  /// The record linked to the account signed in.
  final bool isMe;
  final StaffPhoto? photo;

  /// The services she does.
  final List<String> serviceIds;

  /// Null when the database does not tell (a colleague).
  final int? portfolioCount;

  /// When her personal data was erased (US-098), or null.
  final DateTime? dataErasedAt;

  /// The database lets the one signed in change her public profile (the
  /// owner, or the professional herself).
  final bool canEditProfile;

  /// Her photo, specialties, presentation and portfolio were erased.
  bool get dataErased => dataErasedAt != null;

  @override
  bool operator ==(Object other) =>
      other is StaffMember &&
      other.id == id &&
      other.displayName == displayName &&
      other.roleShort == roleShort &&
      other.roleLong == roleLong &&
      other.bio == bio &&
      other.active == active &&
      other.position == position &&
      other.access == access &&
      other.isMe == isMe &&
      other.photo == photo &&
      _sameList(other.serviceIds, serviceIds) &&
      other.portfolioCount == portfolioCount &&
      other.dataErasedAt == dataErasedAt &&
      other.canEditProfile == canEditProfile;

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    roleShort,
    roleLong,
    bio,
    active,
    position,
    access,
    isMe,
    photo,
    Object.hashAll(serviceIds),
    portfolioCount,
    dataErasedAt,
    canEditProfile,
  );
}

/// The next plan, the one that allows more active professionals.
@immutable
class NextPlan {
  const NextPlan({
    required this.code,
    required this.name,
    required this.maxActiveStaff,
  });

  final String code;
  final String name;
  final int maxActiveStaff;

  @override
  bool operator ==(Object other) =>
      other is NextPlan &&
      other.code == code &&
      other.name == name &&
      other.maxActiveStaff == maxActiveStaff;

  @override
  int get hashCode => Object.hash(code, name, maxActiveStaff);
}

/// How many active professionals the salon's plan allows and has
/// (`plan` of `get_salon_team`; `planos.md`). Null max: no limit.
@immutable
class PlanUsage {
  const PlanUsage({
    required this.code,
    required this.name,
    required this.activeStaff,
    this.maxActiveStaff,
    this.next,
  });

  final String code;

  /// "Flor".
  final String name;
  final int activeStaff;

  /// Null for the plan without a limit.
  final int? maxActiveStaff;

  /// Null on the largest plan.
  final NextPlan? next;

  /// No room for one more active professional ("3 de 3", or "4 de 3" after
  /// a smaller plan, FR-019). Only says what the database counted; the
  /// database refuses (`staff_limit_reached`).
  bool get full => maxActiveStaff != null && activeStaff >= maxActiveStaff!;

  /// More active than the plan allows, after the admin moved the salon to a
  /// smaller plan: nobody was deactivated (FR-019).
  bool get over => maxActiveStaff != null && activeStaff > maxActiveStaff!;

  @override
  bool operator ==(Object other) =>
      other is PlanUsage &&
      other.code == code &&
      other.name == name &&
      other.activeStaff == activeStaff &&
      other.maxActiveStaff == maxActiveStaff &&
      other.next == next;

  @override
  int get hashCode =>
      Object.hash(code, name, activeStaff, maxActiveStaff, next);
}

/// What NGW-09 and NGW-10 show: the team in its order and what the one
/// signed in may change (FR-001, FR-008: the database decides).
@immutable
class SalonTeam {
  const SalonTeam({
    this.canEdit = false,
    this.canManageTimeOff = false,
    this.plan,
    this.staff = const [],
  });

  /// The owner may change the team.
  final bool canEdit;

  /// She may launch time off (owner, management, the professional herself).
  final bool canManageTimeOff;
  final PlanUsage? plan;

  /// In the order the client sees them.
  final List<StaffMember> staff;

  bool get isEmpty => staff.isEmpty;

  List<StaffMember> get active => [
    for (final member in staff)
      if (member.active) member,
  ];

  List<StaffMember> get inactive => [
    for (final member in staff)
      if (!member.active) member,
  ];

  /// The record of the one signed in, if she has one.
  StaffMember? get me {
    for (final member in staff) {
      if (member.isMe) return member;
    }
    return null;
  }

  /// The professional [id], or null when she is not of the salon.
  StaffMember? byId(String id) {
    for (final member in staff) {
      if (member.id == id) return member;
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is SalonTeam &&
      other.canEdit == canEdit &&
      other.canManageTimeOff == canManageTimeOff &&
      other.plan == plan &&
      _sameMembers(other.staff, staff);

  @override
  int get hashCode =>
      Object.hash(canEdit, canManageTimeOff, plan, Object.hashAll(staff));
}

bool _sameList(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameMembers(List<StaffMember> a, List<StaffMember> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
