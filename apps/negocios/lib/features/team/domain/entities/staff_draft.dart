import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:meta/meta.dart';

/// The longest the database takes for each text (spec 004, checks of
/// `staff_members`). The screen only counts; the database refuses
/// (`invalid_display_name`, `text_too_long`).
abstract final class StaffTextLimits {
  static const int displayNameMin = 2;
  static const int displayName = 40;
  static const int roleShort = 40;
  static const int roleLong = 80;
  static const int bio = 300;
}

/// The public profile of a professional as the form holds it, before it is
/// saved (`save_staff_member` for the owner, `update_staff_profile` for the
/// professional herself, who never changes the name).
@immutable
class StaffDraft {
  const StaffDraft({
    this.id,
    this.displayName = '',
    this.roleShort = '',
    this.roleLong = '',
    this.bio = '',
  });

  /// The draft of [member], as saved.
  factory StaffDraft.of(StaffMember member) => StaffDraft(
    id: member.id,
    displayName: member.displayName,
    roleShort: member.roleShort ?? '',
    roleLong: member.roleLong ?? '',
    bio: member.bio ?? '',
  );

  /// Null for a new professional.
  final String? id;
  final String displayName;
  final String roleShort;
  final String roleLong;
  final String bio;

  StaffDraft copyWith({
    String? displayName,
    String? roleShort,
    String? roleLong,
    String? bio,
  }) => StaffDraft(
    id: id,
    displayName: displayName ?? this.displayName,
    roleShort: roleShort ?? this.roleShort,
    roleLong: roleLong ?? this.roleLong,
    bio: bio ?? this.bio,
  );

  @override
  bool operator ==(Object other) =>
      other is StaffDraft &&
      other.id == id &&
      other.displayName == displayName &&
      other.roleShort == roleShort &&
      other.roleLong == roleLong &&
      other.bio == bio;

  @override
  int get hashCode => Object.hash(id, displayName, roleShort, roleLong, bio);
}
