import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_merge_requests.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/domain/repositories/merge_request_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// What the demonstration client answered, kept in memory.
class DemoMergeRequestsMemory {
  MergeRequestStatus status = MergeRequestStatus.pending;
}

/// [MergeRequestRepository] of the demonstration: the request of Studio
/// Bela Flor (CLI-47), answered only in memory. It plays the part of the
/// database: only an account reads it, an unknown id is not found, and an
/// answer after another one is refused with the state it has.
class DemoMergeRequestRepository implements MergeRequestRepository {
  DemoMergeRequestRepository(this._demo);

  final DemoController _demo;

  DemoMergeRequestsMemory get _memory =>
      _demo.memory(DemoMergeRequestsMemory.new);

  bool get _signedIn => _demo.session.value == DemoSession.signedIn;

  MergeRequest get _request =>
      DemoMergeRequests.belaFlor(_demo.clock.nowUtc(), status: _memory.status);

  @override
  Future<Result<MergeRequest>> get(String id) async {
    final answer = await _demo.respond(() => _request);
    if (answer is! Success<MergeRequest>) return answer;
    if (!_signedIn) return const Failure(UnauthenticatedFailure());
    if (id != DemoMergeRequests.belaFlorId) {
      return const Failure(NotFoundFailure());
    }
    return answer;
  }

  @override
  Future<Result<MergeAnswer>> answer(String id, {required bool accept}) async {
    final answer = await _demo.respond(() {});
    if (answer case Failure(:final failure)) return Failure(failure);
    if (!_signedIn) return const Failure(UnauthenticatedFailure());
    if (id != DemoMergeRequests.belaFlorId) {
      return const Failure(NotFoundFailure());
    }
    final wanted = accept
        ? MergeRequestStatus.accepted
        : MergeRequestStatus.declined;
    final current = _memory.status;
    // The same answer again gives the same state, without changing it.
    if (current == wanted) return Success(_answerOf(wanted));
    if (current != MergeRequestStatus.pending) {
      return Failure(
        ConflictFailure(
          code: ConflictCodes.mergeRequestAnswered,
          cause: AnsweredMergeRequest(current),
        ),
      );
    }
    _memory.status = wanted;
    return Success(_answerOf(wanted));
  }

  static MergeAnswer _answerOf(MergeRequestStatus status) => MergeAnswer(
    status: status,
    movedAppointments: status == MergeRequestStatus.accepted
        ? DemoMergeRequests.completed + DemoMergeRequests.upcoming
        : 0,
  );
}
