import 'package:horelia_cliente/features/booking/data/mappers/agenda_failure_mapper.dart';
import 'package:horelia_cliente/features/salon_merge/data/mappers/merge_request_mapper.dart';
import 'package:horelia_cliente/features/salon_merge/data/models/merge_request_dto.dart';
import 'package:horelia_cliente/features/salon_merge/data/services/merge_request_service.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_cliente/features/salon_merge/domain/repositories/merge_request_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [MergeRequestRepository] on the database (spec 008). The functions
/// decide everything (rule 17); the failures read the way the agenda ones
/// do (`guardAgenda`: no session, not found).
class SupabaseMergeRequestRepository implements MergeRequestRepository {
  SupabaseMergeRequestRepository(this._service);

  final MergeRequestService _service;

  @override
  Future<Result<MergeRequest>> get(String id) => _signedIn(
    () => _guard(
      () async => MergeRequestMapper.toRequest(
        MergeRequestDto.read(await _service.get(id)),
      ),
    ),
  );

  @override
  Future<Result<MergeAnswer>> answer(String id, {required bool accept}) =>
      _signedIn(
        () => _guard(
          () async => MergeRequestMapper.toAnswer(
            MergeAnswerDto.read(await _service.answer(id, accept: accept)),
          ),
        ),
      );

  Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    final result = await guardAgenda(body);
    return switch (result) {
      Success() => result,
      Failure(:final failure) => Failure(MergeRequestMapper.failure(failure)),
    };
  }

  /// A guest has no request to read: the sign-in failure, without a call.
  Future<Result<T>> _signedIn<T>(Future<Result<T>> Function() body) async {
    if (_service.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    return await body();
  }
}
