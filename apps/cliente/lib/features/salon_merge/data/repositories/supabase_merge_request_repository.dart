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
///
/// The id comes from a link (`/merge-requests/<id>`): one that is not a
/// UUID never reaches the database and reads as not found (rule 15), and
/// the text of a server failure never travels in its `cause`, which may
/// reach the error reports.
class SupabaseMergeRequestRepository implements MergeRequestRepository {
  SupabaseMergeRequestRepository(this._service);

  final MergeRequestService _service;

  static final RegExp _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  @override
  Future<Result<MergeRequest>> get(String id) => _signedIn(
    id,
    () => _guard(
      () async => MergeRequestMapper.toRequest(
        MergeRequestDto.read(await _service.get(id)),
        mediaUrl: _service.mediaUrl,
      ),
    ),
  );

  @override
  Future<Result<MergeAnswer>> answer(String id, {required bool accept}) =>
      _signedIn(
        id,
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
      Failure(failure: ServerFailure(:final code, :final stackTrace)) =>
        Failure(ServerFailure(code: code, stackTrace: stackTrace)),
      Failure(:final failure) => Failure(MergeRequestMapper.failure(failure)),
    };
  }

  /// A guest has no request to read: the sign-in failure, without a call.
  /// An id that is not a UUID is not found, without a call.
  Future<Result<T>> _signedIn<T>(
    String id,
    Future<Result<T>> Function() body,
  ) async {
    if (_service.accountId == null) {
      return const Failure(UnauthenticatedFailure());
    }
    if (!_uuid.hasMatch(id)) return const Failure(NotFoundFailure());
    return await body();
  }
}
