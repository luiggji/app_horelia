import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_context.dart';
import 'package:horelia_negocios/features/reviews/domain/use_cases/load_salon_context.dart';

/// What NGW-05 shows around the reviews: the salon's name and color (the
/// switcher on top and the border of the reply), its time zone and the
/// public numbers of its rating. Null while it comes: the reviews never
/// wait for it, and the screen writes days in [fallbackSalonZone] until the
/// salon's own zone arrives.
class SalonContextViewModel extends Cubit<SalonContext?> {
  SalonContextViewModel(this._load, {required this.establishmentId})
    : super(null);

  final LoadSalonContext _load;
  final String establishmentId;

  Future<void> load() async {
    final context = await _load(establishmentId);
    if (!isClosed) emit(context);
  }
}
