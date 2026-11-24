import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Excluir a sua conta (CLI-64): says what happens before the final sheet
/// asks for the code that confirms it.
class DeleteAccountViewModel extends Cubit<DeleteAccountState> {
  DeleteAccountViewModel(this._accounts)
    : super(const DeleteAccountState.initial());

  final AccountRepository _accounts;

  /// Reads what the deletion undoes, also to try again.
  Future<void> load() async {
    emit(const DeleteAccountState.loading());
    final result = await _accounts.deletionSummary();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) when value.blockingEstablishments.isNotEmpty =>
        DeleteAccountState.blocked(value),
      Success(:final value) => DeleteAccountState.ready(value),
      Failure(:final failure) => DeleteAccountState.failure(failure),
    });
  }

  /// How the final sheet ended (FR-028): the account is gone.
  void finish(AccountDeletion deletion) {
    if (isClosed || state is! DeleteAccountReady) return;
    emit(switch (deletion) {
      AccountDeletion.deleted => const DeleteAccountState.deleted(),
    });
  }

  /// The database refused the deletion because she became the only owner of
  /// an open establishment while the sheet was open: the summary is read
  /// again and shows the refusal (contracts/app.md).
  Future<void> refused() async {
    if (isClosed) return;
    await load();
  }
}
