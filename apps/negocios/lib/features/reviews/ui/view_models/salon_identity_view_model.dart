import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';

/// The name and the color of the salon on NGW-05 (the switcher on top and
/// the border of the reply), from the salons of the account. Null while it
/// comes or when it cannot be read: the screen then says "o salão" and the
/// border takes the neutral color; the reviews never wait for it.
class SalonIdentityViewModel extends Cubit<MyEstablishment?> {
  SalonIdentityViewModel(this._repository, {required this.establishmentId})
    : super(null);

  final EstablishmentsRepository _repository;
  final String establishmentId;

  Future<void> load() async {
    final result = await _repository.list();
    if (isClosed) return;
    if (result case Success(:final value)) emit(value.byId(establishmentId));
  }
}
