import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/clients/data/mappers/clients_mapper.dart';
import 'package:horelia_negocios/features/clients/data/models/clients_dto.dart';
import 'package:horelia_negocios/features/clients/data/services/clients_service.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The `detail` of a refusal: Postgres sends it as text (JSON) or as an
/// object; anything else reads as null.
Object? refusalDetail(Object? cause) {
  if (cause is! PostgrestException) return null;
  final details = cause.details;
  if (details is String) {
    try {
      return jsonDecode(details);
    } on FormatException {
      return null;
    }
  }
  return details;
}

/// [ClientsRepository] over a [ClientsService] (Supabase, or the
/// demonstration shaped by the same contract), through `guardSupabase`.
///
/// Two refusals are answers, not failures: `note_changed` brings the
/// current note ([NoteChanged]) and `phone_in_use` the record that has the
/// phone ([ContactPhoneInUse]). Neither puts the text or the name in a
/// failure, which may reach a log (FR-037).
class SupabaseClientsRepository implements ClientsRepository {
  SupabaseClientsRepository(this._service);

  final ClientsService _service;

  @override
  Future<Result<ClientsPage>> list(
    String establishmentId, {
    String? query,
    ClientsCursor? cursor,
    int limit = 30,
  }) => guardSupabase(
    () async => ClientsMapper.page(
      ClientsPageDto.fromJson(
        await _service.listSalonClients(
          establishmentId: establishmentId,
          query: query,
          cursor: cursor == null ? null : ClientsMapper.cursor(cursor),
          limit: limit,
        ),
      ),
    ),
  );

  @override
  Future<Result<ClientRecordRead>> record(
    String clientId, {
    DateTime? before,
  }) async {
    final result = await guardSupabase(
      () async => ClientsMapper.record(
        ClientRecordDto.fromJson(
          await _service.getSalonClient(
            clientId,
            before: before?.toIso8601String(),
          ),
        ),
      ),
    );
    return switch (result) {
      Success(:final ClientRecordRead value) => Success(value),
      Success() => const Failure(NotFoundFailure()),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<ClientChoice>> create(
    String establishmentId, {
    required String fullName,
    required String phoneE164,
  }) async {
    final result = await guardSupabase(
      () async => ClientsMapper.choice(
        ClientChoiceDto.fromJson(
          await _service.createSalonClient(
            establishmentId: establishmentId,
            fullName: fullName,
            phoneE164: phoneE164,
          ),
        ),
      ),
    );
    return switch (result) {
      Success(:final ClientChoice value) => Success(value),
      Success() => const Failure(UnexpectedFailure()),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<ContactUpdateOutcome>> updateContact(
    String clientId, {
    required String fullName,
    required String phoneE164,
  }) async {
    final result = await guardSupabase(
      () => _service.updateSalonClient(
        clientId: clientId,
        fullName: fullName,
        phoneE164: phoneE164,
      ),
    );
    switch (result) {
      case Success(:final value):
        final contact = ClientsMapper.contact(
          ClientDto.fromJson(JsonReader.map(value)['client'] ?? value),
        );
        return contact == null
            ? const Failure(UnexpectedFailure())
            : Success(ContactUpdated(contact));
      case Failure(
        failure: ConflictFailure(code: ConflictCodes.phoneInUse, :final cause),
      ):
        final detail = JsonReader.map(refusalDetail(cause));
        return Success(
          ContactPhoneInUse(
            clientId: JsonReader.string(detail['client_id']) ?? '',
            name: JsonReader.string(detail['name']),
          ),
        );
      case Failure(:final failure):
        return Failure(failure);
    }
  }

  @override
  Future<Result<NoteSaveOutcome>> saveNote(
    String clientId, {
    required String body,
    required DateTime? expected,
  }) async {
    final result = await guardSupabase(
      () => _service.saveClientNote(
        clientId: clientId,
        body: body,
        expectedUpdatedAt: expected?.toIso8601String(),
      ),
    );
    return switch (result) {
      Success(:final value) => Success(
        NoteSaved(
          ClientsMapper.note(
            JsonReader.map(value)['note'] == null
                ? null
                : ClientNoteDto.fromJson(JsonReader.map(value)['note']),
          ),
        ),
      ),
      Failure(
        failure: ConflictFailure(code: ConflictCodes.noteChanged, :final cause),
      ) =>
        Success(
          NoteChanged(
            ClientsMapper.note(ClientNoteDto.fromJson(refusalDetail(cause))),
          ),
        ),
      Failure(:final failure) => Failure(failure),
    };
  }

  @override
  Future<Result<int>> erase(String clientId) => guardSupabase(
    () async => JsonReader.integer(
      JsonReader.map(
        await _service.eraseSalonClient(clientId),
      )['cancelled_appointments'],
    ),
  );

  @override
  Future<Result<MergeState>> requestMerge({
    required String unlinkedClientId,
    required String linkedClientId,
  }) async {
    final result = await guardSupabase(
      () => _service.requestClientMerge(
        unlinkedClientId: unlinkedClientId,
        linkedClientId: linkedClientId,
      ),
    );
    return switch (result) {
      Success(:final value) => Success(
        ClientsMapper.merge(MergeDto.fromJson(JsonReader.map(value)['merge'])),
      ),
      Failure(:final ConflictFailure failure) => Failure(_withDate(failure)),
      Failure(:final failure) => Failure(failure),
    };
  }

  /// `merge_request_open` and `merge_request_too_soon` keep their date in
  /// the failure ([ClientsRepository]).
  static ConflictFailure _withDate(ConflictFailure failure) {
    final detail = JsonReader.map(refusalDetail(failure.cause));
    final date = switch (failure.code) {
      ConflictCodes.mergeRequestOpen => JsonReader.instant(
        detail['expires_at'],
      ),
      ConflictCodes.mergeRequestTooSoon => JsonReader.instant(
        detail['next_request_at'],
      ),
      _ => null,
    };
    if (date == null) return failure;
    return ConflictFailure(
      code: failure.code,
      detail: date.toIso8601String(),
      cause: failure.cause,
      stackTrace: failure.stackTrace,
    );
  }
}
