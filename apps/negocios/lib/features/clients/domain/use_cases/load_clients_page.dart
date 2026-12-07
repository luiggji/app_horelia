import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/repositories/clients_repository.dart';

/// A page of the clients of the salon with the salon's own time zone (a use
/// case, because it joins two repositories). The list does not bring the
/// zone; it is the one the agenda of the salon reads, asked once. Without
/// it the page fails: the days of the last visits are never shown in a
/// zone made up (rule 7; a salon of the seed is in Manaus).
class LoadClientsPage {
  LoadClientsPage({
    required this._clients,
    required this._agenda,
    this._clock = const SystemClock(),
  });

  final ClientsRepository _clients;
  final SalonAgendaRepository _agenda;
  final Clock _clock;

  final Map<String, EstablishmentTimeZone> _zones = {};

  Future<Result<ClientsPage>> call(
    String establishmentId, {
    String? query,
    ClientsCursor? cursor,
    int limit = 30,
  }) async {
    final page = await _clients.list(
      establishmentId,
      query: query,
      cursor: cursor,
      limit: limit,
    );
    switch (page) {
      case Failure(:final failure):
        return Failure(failure);
      case Success(:final value) when value.zone != null:
        _zones[establishmentId] = value.zone!;
        return page;
      case Success(:final value):
        final zone = await _zone(establishmentId);
        return switch (zone) {
          Success(value: final zone) => Success(
            ClientsPage(items: value.items, next: value.next, zone: zone),
          ),
          Failure(:final failure) => Failure(failure),
        };
    }
  }

  Future<Result<EstablishmentTimeZone>> _zone(String establishmentId) async {
    final known = _zones[establishmentId];
    if (known != null) return Success(known);
    // Any day serves: only the salon's data of the read is used.
    final now = _clock.nowUtc();
    final agenda = await _agenda.agenda(
      establishmentId: establishmentId,
      from: SalonDate(now.year, now.month, now.day),
      view: AgendaView.day,
    );
    return switch (agenda) {
      Success(:final value) => Success(
        _zones[establishmentId] = value.establishment.zone,
      ),
      Failure(:final failure) => Failure(failure),
    };
  }
}
