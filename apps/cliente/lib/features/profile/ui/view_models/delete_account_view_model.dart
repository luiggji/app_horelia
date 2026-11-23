import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_cliente/features/profile/domain/repositories/account_repository.dart';
import 'package:horelia_cliente/features/profile/ui/view_models/delete_account_state.dart';
import 'package:horelia_core/horelia_core.dart';

/// Excluir a sua conta (CLI-64): says what happens, then asks for the
/// confirmation.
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
      Success(:final value) => DeleteAccountState.ready(value),
      Failure(:final failure) => DeleteAccountState.failure(failure),
    });
  }

  /// "Excluir minha conta", after she confirmed she understands.
  Future<void> confirm() async {
    final current = state;
    if (current is! DeleteAccountReady || current.deleting) return;
    emit(DeleteAccountState.ready(current.summary, deleting: true));
    final result = await _accounts.deleteAccount();
    if (isClosed) return;
    emit(switch (result) {
      Success(value: AccountDeletion.deleted) =>
        const DeleteAccountState.deleted(),
      Success(value: AccountDeletion.simulated) => DeleteAccountState.ready(
        current.summary,
        simulated: true,
      ),
      Failure(:final failure) => DeleteAccountState.ready(
        current.summary,
        deleteFailure: failure,
      ),
    });
  }
}
