import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/team/domain/repositories/salon_team_repository.dart';

/// Tells the error reporting that something failed, by a short [code] and
/// the kind of [failure] only: never a path, a name nor a text.
typedef FailureReport = void Function(String code, AppFailure failure);

/// Erases the personal data of a deactivated professional (spec 009, US-098;
/// a use case because it joins the database and the storage): the database
/// erases the photo, specialties, presentation and portfolio and returns the
/// files; then the files leave `catalog-media`. A failure in the storage
/// does not undo the erasing: it only goes to the error reporting, without
/// the paths, and the daily cleaning of spec 004 (FR-037) removes them.
class EraseStaffMemberData {
  const EraseStaffMemberData(this._team, {this._report});

  final SalonTeamRepository _team;
  final FailureReport? _report;

  /// The code the error reporting receives when the files stay.
  static const String storageFailureCode = 'staff_erase_storage_failed';

  Future<Result<void>> call(String staffMemberId) async {
    final erased = await _team.eraseData(staffMemberId);
    if (erased case Failure(:final failure)) return Failure(failure);
    final paths = erased.valueOrNull!;
    if (paths.isEmpty) return const Success(null);
    final removed = await _team.removeFiles(paths);
    if (removed case Failure(:final failure)) {
      _report?.call(storageFailureCode, failure);
    }
    return const Success(null);
  }
}
