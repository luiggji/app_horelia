import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

/// Saves the note of the record (FR-017): at most 500 letters, empty
/// erases it. When someone changed it after the screen read it, nothing is
/// saved and [NoteChanged] brings the version on the server, so her text is
/// never lost (`note_changed`, R14).
class SaveClientNote {
  const SaveClientNote(this._repository);

  /// The field of the note in [ValidationFailure].
  static const String field = 'note';

  final ClientsRepository _repository;

  Future<Result<NoteSaveOutcome>> call({
    required String clientId,
    required String body,
    required ClientNote? read,
  }) async {
    final text = body.trim();
    if (text.length > ClientNote.maxLength) {
      return const Failure(
        ValidationFailure(field: field, reason: ValidationReason.tooLong),
      );
    }
    return await _repository.saveNote(
      clientId,
      body: text,
      expected: read?.updatedAt,
    );
  }
}
