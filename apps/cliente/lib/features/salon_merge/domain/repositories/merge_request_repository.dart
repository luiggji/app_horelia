import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';

/// The requests of a salon to join her history (spec 008, US7). Only the
/// account of the request reads or answers it; anything else is
/// [NotFoundFailure], never telling whether it exists.
abstract interface class MergeRequestRepository {
  /// The request [id], as it stands now. A guest gets
  /// [UnauthenticatedFailure].
  Future<Result<MergeRequest>> get(String id);

  /// Answers the request [id]: [accept] joins the history, otherwise
  /// nothing changes. The same answer twice gives the same state. Refusals:
  /// `merge_request_expired`, `merge_request_answered` (with an
  /// [AnsweredMergeRequest] as the cause), `merge_not_suggested` and
  /// `account_deleted`, as [ConflictFailure].
  Future<Result<MergeAnswer>> answer(String id, {required bool accept});
}
