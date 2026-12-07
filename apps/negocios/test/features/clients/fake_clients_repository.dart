import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

/// A [ClientsRepository] that answers what the test sets and records what
/// it was asked.
class FakeClientsRepository implements ClientsRepository {
  Result<ClientsPage> listResult = const Success(ClientsPage(items: []));
  Result<ClientRecordRead>? recordResult;

  /// The answer for one record, before [recordResult].
  final Map<String, Result<ClientRecordRead>> recordById = {};
  Result<ClientChoice>? createResult;
  Result<ContactUpdateOutcome>? updateResult;
  Result<NoteSaveOutcome>? noteResult;
  Result<int> eraseResult = const Success(0);
  Result<MergeState>? mergeResult;

  final List<String> calls = [];
  String? lastQuery;
  ClientsCursor? lastCursor;
  String? lastName;
  String? lastPhone;
  String? lastBody;
  DateTime? lastExpected;

  @override
  Future<Result<ClientsPage>> list(
    String establishmentId, {
    String? query,
    ClientsCursor? cursor,
    int limit = 30,
  }) async {
    calls.add('list');
    lastQuery = query;
    lastCursor = cursor;
    return listResult;
  }

  @override
  Future<Result<ClientRecordRead>> record(
    String clientId, {
    DateTime? before,
  }) async {
    calls.add('record:$clientId');
    return recordById[clientId] ??
        recordResult ??
        const Failure(NotFoundFailure());
  }

  @override
  Future<Result<ClientChoice>> create(
    String establishmentId, {
    required String fullName,
    required String phoneE164,
  }) async {
    calls.add('create');
    lastName = fullName;
    lastPhone = phoneE164;
    return createResult ?? const Failure(UnexpectedFailure());
  }

  @override
  Future<Result<ContactUpdateOutcome>> updateContact(
    String clientId, {
    required String fullName,
    required String phoneE164,
  }) async {
    calls.add('update');
    lastName = fullName;
    lastPhone = phoneE164;
    return updateResult ?? const Failure(UnexpectedFailure());
  }

  @override
  Future<Result<NoteSaveOutcome>> saveNote(
    String clientId, {
    required String body,
    required DateTime? expected,
  }) async {
    calls.add('note');
    lastBody = body;
    lastExpected = expected;
    return noteResult ?? const Failure(UnexpectedFailure());
  }

  @override
  Future<Result<int>> erase(String clientId) async {
    calls.add('erase');
    return eraseResult;
  }

  @override
  Future<Result<MergeState>> requestMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  }) async {
    calls.add('merge');
    return mergeResult ?? const Failure(UnexpectedFailure());
  }
}
