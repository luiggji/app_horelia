import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

/// The name and phone typed in "Cliente nova" or in "Corrigir nome e
/// celular", checked before they are sent (US-081, FR-006, R18).
abstract final class ClientContactInput {
  /// The field of the name in [ValidationFailure].
  static const String nameField = 'name';

  /// The longest name the database accepts (`invalid_client_name`).
  static const int maxNameLength = 80;

  /// The cleaned name, or why it cannot be one.
  static Result<String> name(String input) {
    final value = input.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (value.isEmpty) {
      return const Failure(
        ValidationFailure(field: nameField, reason: ValidationReason.required),
      );
    }
    if (value.length > maxNameLength) {
      return const Failure(
        ValidationFailure(field: nameField, reason: ValidationReason.tooLong),
      );
    }
    return Success(value);
  }

  /// The phone in E.164: a Brazilian mobile, or, with [foreign] ("outro
  /// país"), any number with its country code.
  static Result<String> phone(String input, {required bool foreign}) {
    if (foreign) {
      return switch (ForeignPhone.parse(input)) {
        Success(:final value) => Success(value.e164),
        Failure(:final failure) => Failure(failure),
      };
    }
    return switch (BrazilianMobilePhone.parse(input)) {
      Success(:final value) => Success(value.e164),
      Failure(:final failure) => Failure(failure),
    };
  }
}

/// "Cliente nova" (US-081): checks the name and phone and asks the salon's
/// records for one. When the phone is already in a record of the salon,
/// that record comes back with [ClientChoice.existing] and nothing is
/// written; for a professional who does not see that record yet, it comes
/// with the name only, and after she books it becomes hers (P3A).
///
/// Never looks for accounts of Horélia (choice 5).
class CreateOrFindClient {
  const CreateOrFindClient(this._repository);

  final ClientsRepository _repository;

  Future<Result<ClientChoice>> call({
    required String establishmentId,
    required String name,
    required String phone,
    required bool foreign,
  }) async {
    final cleanName = ClientContactInput.name(name);
    if (cleanName case Failure(:final failure)) return Failure(failure);
    final e164 = ClientContactInput.phone(phone, foreign: foreign);
    if (e164 case Failure(:final failure)) return Failure(failure);
    return await _repository.create(
      establishmentId,
      fullName: (cleanName as Success<String>).value,
      phoneE164: (e164 as Success<String>).value,
    );
  }
}
