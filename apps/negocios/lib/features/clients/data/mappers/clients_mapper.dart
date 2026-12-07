import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/clients/data/models/clients_dto.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';

/// From the answers of the client records to the entities (DTO ≠ entity).
abstract final class ClientsMapper {
  static DateTime? _instant(String? value) =>
      value == null ? null : DateTime.tryParse(value)?.toUtc();

  /// A page of the list; items without an id or a name are left out.
  static ClientsPage page(ClientsPageDto dto) => ClientsPage(
    zone: dto.timezone == null ? null : SalonAgendaMapper.zoneOf(dto.timezone),
    items: [
      for (final item in dto.items)
        if (item.clientId case final String id)
          SalonClient(
            id: id,
            name: item.name ?? '',
            whatsappE164: item.whatsappE164,
            hasApp: item.hasApp,
            lastVisitAt: _instant(item.lastVisitAt),
            possibleDuplicate: item.possibleDuplicate,
          ),
    ],
    next: dto.nextClientId == null
        ? null
        : ClientsCursor(
            clientId: dto.nextClientId!,
            lastVisitAt: _instant(dto.nextLastVisitAt),
            name: dto.nextName,
          ),
  );

  /// The cursor as the function takes it back, with the name it orders
  /// the clients without a visit by (without it, the next page of those
  /// would start over).
  static Map<String, Object?> cursor(ClientsCursor cursor) => {
    'last_visit_at': cursor.lastVisitAt?.toIso8601String(),
    'client_id': cursor.clientId,
    if (cursor.name case final String name) 'name': name,
  };

  /// The name and contact of a record; null without an id.
  static ClientContact? contact(ClientDto dto) => dto.id == null
      ? null
      : ClientContact(
          id: dto.id!,
          name: dto.name,
          whatsappE164: dto.whatsappE164,
          hasApp: dto.hasApp,
        );

  /// The record chosen or made in "Cliente nova"; null without an id.
  static ClientChoice? choice(ClientChoiceDto dto) {
    final contact = ClientsMapper.contact(dto.client);
    return contact == null
        ? null
        : ClientChoice(contact: contact, existing: dto.existing);
  }

  /// The note; null without a body or a version.
  static ClientNote? note(ClientNoteDto? dto) {
    final updatedAt = _instant(dto?.updatedAt);
    final body = dto?.body;
    if (body == null || updatedAt == null) return null;
    return ClientNote(
      body: body,
      updatedAt: updatedAt,
      updatedByName: dto?.updatedByName,
    );
  }

  /// The merge of the record with its pair.
  static MergeState merge(MergeDto dto) => MergeState(
    status: switch (dto.state) {
      'suggested' => ClientMergeStatus.suggested,
      'pending' => ClientMergeStatus.pending,
      'expired' => ClientMergeStatus.expired,
      'declined' => ClientMergeStatus.declined,
      'accepted' => ClientMergeStatus.accepted,
      _ => ClientMergeStatus.none,
    },
    otherClientId: dto.otherClientId,
    otherName: dto.otherName,
    expiresAt: _instant(dto.expiresAt),
    nextRequestAt: _instant(dto.nextRequestAt),
  );

  /// The record, or where it was merged; null when the answer has neither.
  static ClientRecordRead? record(ClientRecordDto dto) {
    if (dto.mergedIntoClientId case final String id) {
      return ClientRecordMerged(id);
    }
    final client = dto.client;
    final id = client?.id;
    final since = _instant(client?.since);
    if (client == null || id == null || since == null) return null;
    final stats = dto.stats ?? const ClientStatsDto();
    final actions = dto.actions ?? const ClientActionsDto();
    return ClientRecordFound(
      SalonClientRecord(
        id: id,
        establishmentId: client.establishmentId ?? '',
        zone: SalonAgendaMapper.zoneOf(client.timezone),
        name: client.name,
        whatsappE164: client.whatsappE164,
        hasApp: client.hasApp,
        accountDeleted: client.accountDeleted,
        since: since,
        stats: ClientStats(
          completed: stats.completed,
          noShow: stats.noShow,
          cancelledByClient: stats.cancelledByClient,
          cancelledByEstablishment: stats.cancelledByEstablishment,
          lastVisitAt: _instant(stats.lastVisitAt),
        ),
        note: note(dto.note),
        appointments: [
          for (final item in dto.appointments)
            if ((item.appointmentId, _instant(item.startsAt)) case (
              final String appointmentId,
              final DateTime startsAt,
            ))
              ClientAppointment(
                appointmentId: appointmentId,
                startsAt: startsAt,
                status: SalonAgendaMapper.statusOf(item.status),
                services: item.services,
                staffNames: item.staffDisplayNames,
                source: SalonAgendaMapper.sourceOf(item.source),
                fitIn: item.fitIn,
              ),
        ],
        nextBefore: _instant(dto.nextBefore),
        merge: dto.merge == null ? null : merge(dto.merge!),
        actions: ClientRecordActions(
          canBook: actions.canBook,
          canEditContact: actions.canEditContact,
          canEditNote: actions.canEditNote,
          canRequestMerge: actions.canRequestMerge,
          canErase: actions.canErase,
          upcomingCount: actions.upcomingCount,
        ),
      ),
    );
  }
}
