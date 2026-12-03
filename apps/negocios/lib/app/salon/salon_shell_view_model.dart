import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';

/// The salon around a screen of the group "Salão" (NGW-06): its name for
/// the switcher, its situation for the notice on top and her role for the
/// menu. Null while it comes or when it cannot be read: the screen below
/// never waits for it, and its own read says whether the salon is hers.
class SalonShellViewModel extends Cubit<MyEstablishment?> {
  SalonShellViewModel(this._establishments, {required this.establishmentId})
    : super(null);

  final EstablishmentsRepository _establishments;
  final String establishmentId;

  Future<void> load() async {
    final result = await _establishments.list();
    if (isClosed) return;
    emit(result.valueOrNull?.byId(establishmentId));
  }
}
