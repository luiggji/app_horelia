import 'package:horelia_negocios/features/agenda/data/mappers/salon_agenda_mapper.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';

const String salonId = '11111111-1111-4111-8111-111111111111';
const String ana = '22222222-2222-4222-8222-000000000001';
const String bia = '22222222-2222-4222-8222-000000000002';
const String apptId = '33333333-3333-4333-8333-000000000001';

/// An answer of `get_salon_agenda` exactly as rpc-salao.md, for Friday 27
/// November 2026 in São Paulo (UTC−3).
Map<String, Object?> agendaJson({
  String role = 'owner',
  String? viewerStaff,
  List<Map<String, Object?>>? entries,
  List<Map<String, Object?>> unclosed = const [],
  String status = 'approved',
}) => {
  'establishment': {
    'id': salonId,
    'name': 'Studio Bela Flor',
    'timezone': 'America/Sao_Paulo',
    'status': status,
  },
  'viewer': {'role': role, 'staff_member_id': viewerStaff},
  'staff': [
    {
      'id': bia,
      'display_name': 'Bianca',
      'active': true,
      'sort_order': 2,
      'photo_path': null,
    },
    {
      'id': ana,
      'display_name': 'Ana Paula',
      'active': true,
      'sort_order': 1,
      'photo_path': null,
    },
  ],
  'days': [
    {
      'date': '2026-11-27',
      'open': true,
      'work': [
        {
          'staff_member_id': ana,
          'starts_at': '2026-11-27T12:00:00Z',
          'ends_at': '2026-11-27T21:00:00Z',
        },
        {
          'staff_member_id': bia,
          'starts_at': '2026-11-27T12:00:00Z',
          'ends_at': '2026-11-27T21:00:00Z',
        },
      ],
    },
  ],
  'entries':
      entries ??
      [
        {
          'type': 'appointment',
          'appointment_id': apptId,
          'item_id': '44444444-4444-4444-8444-000000000001',
          'staff_member_id': ana,
          'starts_at': '2026-11-27T18:00:00Z',
          'ends_at': '2026-11-27T18:45:00Z',
          'service_name': 'Escova modelada',
          'variant_name': null,
          'addon_names': <String>[],
          'client': {'name': 'Maria Souza', 'whatsapp_e164': '+5543999990000'},
          'status': 'confirmed',
          'attendance': 'confirmed',
          'note': 'Sem cheiro, por favor.',
          'flags': ['late_reschedule', 'unknown_flag'],
        },
        {
          'type': 'buffer',
          'appointment_id': apptId,
          'staff_member_id': ana,
          'starts_at': '2026-11-27T18:45:00Z',
          'ends_at': '2026-11-27T19:00:00Z',
        },
        {
          'type': 'block',
          'block_id': '55555555-5555-4555-8555-000000000001',
          'staff_member_id': ana,
          'starts_at': '2026-11-27T15:00:00Z',
          'ends_at': '2026-11-27T16:00:00Z',
          'note': 'Curso on-line',
        },
        {
          'type': 'time_off',
          'staff_member_id': bia,
          'starts_at': '2026-11-27T03:00:00Z',
          'ends_at': '2026-11-28T03:00:00Z',
          'label': 'Folga',
        },
        {
          'type': 'busy_elsewhere',
          'staff_member_id': bia,
          'starts_at': '2026-11-27T14:00:00Z',
          'ends_at': '2026-11-27T15:30:00Z',
        },
      ],
  'unclosed': unclosed,
};

SalonAgenda agendaOf([Map<String, Object?>? json]) =>
    SalonAgendaMapper.fromJson(json ?? agendaJson());

/// An answer of `get_salon_appointment` in the shape the mapper reads.
Map<String, Object?> appointmentJson({
  Map<String, Object?> actions = const {
    'can_cancel': true,
    'can_complete': false,
    'can_mark_no_show': false,
    'can_correct': false,
  },
  String status = 'confirmed',
  String establishmentId = salonId,
}) => {
  'appointment': {
    'id': apptId,
    'establishment_id': establishmentId,
    'timezone': 'America/Sao_Paulo',
    'starts_at': '2026-11-27T18:00:00Z',
    'ends_at': '2026-11-27T19:30:00Z',
    'status': status,
    'attendance': 'confirmed',
    'note': 'Sem cheiro, por favor.',
    'client_reason': null,
    'flags': ['late_reschedule'],
    'client': {'name': 'Maria Souza', 'whatsapp_e164': '+5543999990000'},
  },
  'items': [
    {
      'id': 'item-2',
      'service_name': 'Manicure em gel',
      'staff_member_id': bia,
      'staff_display_name': 'Bianca',
      'starts_at': '2026-11-27T18:45:00Z',
      'ends_at': '2026-11-27T19:30:00Z',
      'buffer_minutes': 15,
    },
    {
      'id': 'item-1',
      'service_name': 'Escova modelada',
      'staff_member_id': ana,
      'staff_display_name': 'Ana Paula',
      'starts_at': '2026-11-27T18:00:00Z',
      'ends_at': '2026-11-27T18:45:00Z',
      'buffer_minutes': 15,
    },
  ],
  'history': [
    {
      'at': '2026-11-20T13:05:00Z',
      'actor_role': 'client',
      'actor_name': 'Maria',
      'action': 'appointment.booked',
    },
    {
      'at': '2026-11-27T12:12:00Z',
      'actor_role': 'client',
      'actor_name': 'Maria',
      'action': 'appointment.attendance_confirmed',
    },
  ],
  'actions': actions,
};
