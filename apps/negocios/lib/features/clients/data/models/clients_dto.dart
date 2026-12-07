import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';

part 'clients_dto.freezed.dart';

// The raw answers of the functions of the client records
// (contracts/rpc-salao.md, "Fichas"), read key by key: a value of the wrong
// type reads as missing, so one odd row never breaks the screen.

/// One item of `list_salon_clients`.
@freezed
abstract class SalonClientDto with _$SalonClientDto {
  const factory SalonClientDto({
    String? clientId,
    String? name,
    String? whatsappE164,
    @Default(false) bool hasApp,
    String? lastVisitAt,
    @Default(false) bool possibleDuplicate,
  }) = _SalonClientDto;

  factory SalonClientDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return SalonClientDto(
      clientId: JsonReader.string(map['client_id']),
      name: JsonReader.string(map['name']),
      whatsappE164: JsonReader.string(map['whatsapp_e164']),
      hasApp: JsonReader.boolean(map['has_app']),
      lastVisitAt: JsonReader.string(map['last_visit_at']),
      possibleDuplicate: JsonReader.boolean(map['possible_duplicate']),
    );
  }
}

/// The answer of `list_salon_clients`.
@freezed
abstract class ClientsPageDto with _$ClientsPageDto {
  const factory ClientsPageDto({
    @Default([]) List<SalonClientDto> items,
    String? nextClientId,
    String? nextLastVisitAt,
    String? nextName,
    String? timezone,
  }) = _ClientsPageDto;

  factory ClientsPageDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    final next = JsonReader.map(map['next_cursor']);
    return ClientsPageDto(
      items: [
        for (final item in JsonReader.list(map['items']))
          SalonClientDto.fromJson(item),
      ],
      nextClientId: JsonReader.string(next['client_id']),
      nextLastVisitAt: JsonReader.string(next['last_visit_at']),
      nextName: JsonReader.string(next['name']),
      timezone: JsonReader.string(map['timezone']),
    );
  }
}

/// `client` of `create_salon_client`, `update_salon_client` and
/// `get_salon_client`.
@freezed
abstract class ClientDto with _$ClientDto {
  const factory ClientDto({
    String? id,
    String? establishmentId,
    String? timezone,
    String? name,
    String? whatsappE164,
    @Default(false) bool hasApp,
    @Default(false) bool accountDeleted,
    String? since,
  }) = _ClientDto;

  factory ClientDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientDto(
      id: JsonReader.string(map['id']),
      establishmentId: JsonReader.string(map['establishment_id']),
      timezone: JsonReader.string(map['timezone']),
      name: JsonReader.string(map['name']),
      whatsappE164: JsonReader.string(map['whatsapp_e164']),
      hasApp: JsonReader.boolean(map['has_app']),
      accountDeleted: JsonReader.boolean(map['account_deleted']),
      since: JsonReader.string(map['since']),
    );
  }
}

/// The answer of `create_salon_client`.
@freezed
abstract class ClientChoiceDto with _$ClientChoiceDto {
  const factory ClientChoiceDto({
    required ClientDto client,
    @Default(false) bool existing,
  }) = _ClientChoiceDto;

  factory ClientChoiceDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientChoiceDto(
      client: ClientDto.fromJson(map['client']),
      existing: JsonReader.boolean(map['existing']),
    );
  }
}

/// `note`, in `get_salon_client`, `save_client_note` and the detail of
/// `note_changed`.
@freezed
abstract class ClientNoteDto with _$ClientNoteDto {
  const factory ClientNoteDto({
    String? body,
    String? updatedAt,
    String? updatedByName,
  }) = _ClientNoteDto;

  factory ClientNoteDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientNoteDto(
      body: JsonReader.string(map['body']),
      updatedAt: JsonReader.string(map['updated_at']),
      updatedByName: JsonReader.string(map['updated_by_name']),
    );
  }
}

/// `stats` of `get_salon_client`.
@freezed
abstract class ClientStatsDto with _$ClientStatsDto {
  const factory ClientStatsDto({
    @Default(0) int completed,
    @Default(0) int noShow,
    @Default(0) int cancelledByClient,
    @Default(0) int cancelledByEstablishment,
    String? lastVisitAt,
  }) = _ClientStatsDto;

  factory ClientStatsDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientStatsDto(
      completed: JsonReader.integer(map['completed']),
      noShow: JsonReader.integer(map['no_show']),
      cancelledByClient: JsonReader.integer(map['cancelled_by_client']),
      cancelledByEstablishment: JsonReader.integer(
        map['cancelled_by_establishment'],
      ),
      lastVisitAt: JsonReader.string(map['last_visit_at']),
    );
  }
}

/// `merge` of `get_salon_client` and `request_client_merge`.
@freezed
abstract class MergeDto with _$MergeDto {
  const factory MergeDto({
    String? state,
    String? otherClientId,
    String? otherName,
    String? expiresAt,
    String? nextRequestAt,
  }) = _MergeDto;

  factory MergeDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return MergeDto(
      state: JsonReader.string(map['state']),
      otherClientId: JsonReader.string(map['other_client_id']),
      otherName: JsonReader.string(map['other_name']),
      expiresAt: JsonReader.string(map['expires_at']),
      nextRequestAt: JsonReader.string(map['next_request_at']),
    );
  }
}

/// `actions` of `get_salon_client`.
@freezed
abstract class ClientActionsDto with _$ClientActionsDto {
  const factory ClientActionsDto({
    @Default(false) bool canBook,
    @Default(false) bool canEditContact,
    @Default(false) bool canEditNote,
    @Default(false) bool canRequestMerge,
    @Default(false) bool canErase,
    @Default(0) int upcomingCount,
  }) = _ClientActionsDto;

  factory ClientActionsDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientActionsDto(
      canBook: JsonReader.boolean(map['can_book']),
      canEditContact: JsonReader.boolean(map['can_edit_contact']),
      canEditNote: JsonReader.boolean(map['can_edit_note']),
      canRequestMerge: JsonReader.boolean(map['can_request_merge']),
      canErase: JsonReader.boolean(map['can_erase']),
      upcomingCount: JsonReader.integer(map['upcoming_count']),
    );
  }
}

/// One item of `appointments` in `get_salon_client`.
@freezed
abstract class ClientAppointmentDto with _$ClientAppointmentDto {
  const factory ClientAppointmentDto({
    String? appointmentId,
    String? startsAt,
    String? status,
    @Default([]) List<String> services,
    @Default([]) List<String> staffDisplayNames,
    String? source,
    @Default(false) bool fitIn,
  }) = _ClientAppointmentDto;

  factory ClientAppointmentDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    return ClientAppointmentDto(
      appointmentId: JsonReader.string(map['appointment_id']),
      startsAt: JsonReader.string(map['starts_at']),
      status: JsonReader.string(map['status']),
      services: JsonReader.strings(map['services']),
      staffDisplayNames: JsonReader.strings(map['staff_display_names']),
      source: JsonReader.string(map['source']),
      fitIn: JsonReader.boolean(map['fit_in']),
    );
  }
}

/// The answer of `get_salon_client`: the record, or only
/// `merged_into_client_id` when it was merged.
@freezed
abstract class ClientRecordDto with _$ClientRecordDto {
  const factory ClientRecordDto({
    String? mergedIntoClientId,
    ClientDto? client,
    ClientStatsDto? stats,
    ClientNoteDto? note,
    @Default([]) List<ClientAppointmentDto> appointments,
    String? nextBefore,
    MergeDto? merge,
    ClientActionsDto? actions,
  }) = _ClientRecordDto;

  factory ClientRecordDto.fromJson(Object? json) {
    final map = JsonReader.map(json);
    Object? present(String key) => map[key] is Map ? map[key] : null;
    return ClientRecordDto(
      mergedIntoClientId: JsonReader.string(map['merged_into_client_id']),
      client: present('client') == null
          ? null
          : ClientDto.fromJson(map['client']),
      stats: present('stats') == null
          ? null
          : ClientStatsDto.fromJson(map['stats']),
      note: present('note') == null
          ? null
          : ClientNoteDto.fromJson(map['note']),
      appointments: [
        for (final item in JsonReader.list(map['appointments']))
          ClientAppointmentDto.fromJson(item),
      ],
      nextBefore: JsonReader.string(map['next_before']),
      merge: present('merge') == null ? null : MergeDto.fromJson(map['merge']),
      actions: present('actions') == null
          ? null
          : ClientActionsDto.fromJson(map['actions']),
    );
  }
}
