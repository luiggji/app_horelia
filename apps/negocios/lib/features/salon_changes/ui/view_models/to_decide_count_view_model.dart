import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/to_decide_repository.dart';

/// The number beside "Para decidir" in the menu (NGW-06, P1-B): the times
/// waiting for a decision in [establishmentId]. Null while it comes or when
/// it cannot be read: the menu then shows no number.
class ToDecideCountViewModel extends Cubit<int?> {
  ToDecideCountViewModel(this._repository, {required this.establishmentId})
    : super(null);

  final ToDecideRepository _repository;
  final String establishmentId;

  Future<void> load() async {
    final result = await _repository.listFlagged(establishmentId);
    if (isClosed) return;
    emit(result.valueOrNull?.total);
  }
}
