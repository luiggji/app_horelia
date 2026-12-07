import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';

/// The client records of a salon (spec 008, contracts/rpc-salao.md,
/// "Fichas"). The database decides who sees and changes what (R16); the
/// repository never throws (`Result`).
///
/// The refusals that carry a date keep it in [ConflictFailure.detail] as an
/// ISO instant: `merge_request_open` (until when the request waits),
/// `merge_request_too_soon` (from when she can ask again).
abstract interface class ClientsRepository {
  /// A page of the live records, the most recent visit first; [query] of 2
  /// letters or more looks in the names (without accents) and phones.
  Future<Result<ClientsPage>> list(
    String establishmentId, {
    String? query,
    ClientsCursor? cursor,
    int limit = 30,
  });

  /// The record [clientId]; [before] asks for the next page of its history.
  Future<Result<ClientRecordRead>> record(String clientId, {DateTime? before});

  /// A record without an account, or the one that already has the phone.
  Future<Result<ClientChoice>> create(
    String establishmentId, {
    required String fullName,
    required String phoneE164,
  });

  /// Corrects the name and phone of a record without an account.
  Future<Result<ContactUpdateOutcome>> updateContact(
    String clientId, {
    required String fullName,
    required String phoneE164,
  });

  /// Saves [body] (empty erases) if the note is still [expected] (null when
  /// there was none).
  Future<Result<NoteSaveOutcome>> saveNote(
    String clientId, {
    required String body,
    required DateTime? expected,
  });

  /// Erases the data of a record without an account (owner); the number of
  /// appointments cancelled.
  Future<Result<int>> erase(String clientId);

  /// Asks the client with the app to accept the merge.
  Future<Result<MergeState>> requestMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  });
}
