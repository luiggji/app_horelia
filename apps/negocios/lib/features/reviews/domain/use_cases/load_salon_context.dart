import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_context.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';

/// Gathers the context of NGW-05 from three sources (a use case, because
/// it joins repositories): the salon among hers, the public numbers of its
/// rating and the salon's own time zone. The zone comes from the public
/// read; a salon without a public place (closed, suspended) has it read
/// from its agenda, as the agenda screen does. None of them failing keeps
/// the reviews from showing: what is missing stays null.
class LoadSalonContext {
  LoadSalonContext({
    required this._establishments,
    required this._reviews,
    required this._agenda,
    this._clock = const SystemClock(),
  });

  final EstablishmentsRepository _establishments;
  final SalonReviewsRepository _reviews;
  final SalonAgendaRepository _agenda;
  final Clock _clock;

  Future<SalonContext> call(String establishmentId) async {
    if (!isSalonId(establishmentId)) {
      return SalonContext(zone: fallbackSalonZone);
    }
    final (salons, stats) = await (
      _establishments.list(),
      _reviews.publicStats(establishmentId),
    ).wait;
    final salon = salons.valueOrNull?.byId(establishmentId);
    final publicStats = stats.valueOrNull;
    final zone =
        publicStats?.zone ??
        await _agendaZone(establishmentId) ??
        fallbackSalonZone;
    return SalonContext(zone: zone, salon: salon, stats: publicStats);
  }

  Future<EstablishmentTimeZone?> _agendaZone(String establishmentId) async {
    final result = await _agenda.agenda(
      establishmentId: establishmentId,
      from: SalonDate.of(_clock.nowUtc(), fallbackSalonZone),
      view: AgendaView.day,
    );
    return result.valueOrNull?.establishment.zone;
  }
}
