import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';

/// What a change of the salon reaches, before it is made (FR-003).
abstract interface class ChangePreviewRepository {
  /// The preview of [change] in the salon [establishmentId]. Refusals:
  /// `NotFoundFailure`, `PermissionFailure`, `ConflictFailure`
  /// (`invalid_change`).
  Future<Result<ChangePreview>> preview(
    String establishmentId,
    ScheduleChange change,
  );
}
