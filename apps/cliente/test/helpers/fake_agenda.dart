import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The account the fake agenda signs in.
const String agendaAccountId = '1a2b3c4d-0000-4000-8000-000000000001';

/// One call the app made to a function of the database.
typedef AgendaCall = ({String function, Map<String, Object?> params});

/// The agenda functions on a fake server: each function answers what the
/// test chose, or throws the error the test chose, and every call is kept.
class FakeAgenda {
  FakeAgenda({this.accountId = agendaAccountId});

  /// The account of the session; null signs out.
  String? accountId;

  /// Every call, in order.
  final List<AgendaCall> calls = [];

  /// The answer of each function, by name: a value, or a function of the
  /// parameters. A `PostgrestException` or other error is thrown.
  final Map<String, Object? Function(Map<String, Object?> params)> answers = {};

  /// Answers [function] with [value] (thrown when it is an error).
  void answer(String function, Object? value) =>
      answers[function] = (_) => value;

  /// Answers [function] by refusing with the rule [code] (`P0001`).
  void refuse(String function, String code, {String sqlState = 'P0001'}) =>
      answers[function] = (_) =>
          PostgrestException(message: code, code: sqlState);

  /// The calls of [function].
  List<Map<String, Object?>> paramsOf(String function) => [
    for (final call in calls)
      if (call.function == function) call.params,
  ];

  /// The service over this fake.
  late final AgendaService service = AgendaService(
    (function, params) async {
      calls.add((function: function, params: params));
      final answer = answers[function];
      if (answer == null) throw StateError('no answer for $function');
      final value = answer(params);
      if (value is Exception) throw value;
      if (value is Error) throw value;
      return value;
    },
    accountId: () => accountId,
    mediaUrl: (path) => 'https://media.test/$path',
  );
}

/// An appointment as `get_my_appointment` answers it: a blow-dry with Ana
/// Paula at the Studio, on Friday, 13/11/2026, at 15:00 in São Paulo.
Map<String, Object?> appointmentJson({
  String id = 'a1',
  String status = 'confirmed',
  String startsAt = '2026-11-13T18:00:00Z',
  String endsAt = '2026-11-13T18:45:00Z',
  String freeCancelUntil = '2026-11-12T18:00:00Z',
  bool attendanceRequested = false,
  bool lateRescheduleAvailable = true,
  bool acceptsBookings = true,
  String? professionalName = 'Ana Paula',
  String? variantName,
  String timezone = 'America/Sao_Paulo',
  String reminderLead = 'hours_24',
  bool? bookedByEstablishment,
}) => {
  'id': id,
  'display_status': status,
  'starts_at': startsAt,
  'ends_at': endsAt,
  'timezone': timezone,
  'place': {
    'id': 'p1',
    'slug': 'studio-bela-flor',
    'name': 'Studio Bela Flor',
    'initials': 'BF',
    'accent_color': '#5E7A64',
    'logo_path': 'p1/logo.jpg',
    'address_line': 'Rua das Flores, 120 · Centro',
    'whatsapp_e164': '+5543999990101',
    'accepts_bookings': acceptsBookings,
  },
  'services': [
    {
      'name': 'Escova',
      'variant_name': variantName,
      'addon_names': <String>[],
      'starts_at': startsAt,
      'duration_minutes': 45,
      'price_cents': 8000,
      'price_mode': 'fixed',
      'professional_id': 's1',
      'professional_name': professionalName,
      'image_path': null,
    },
  ],
  'total_cents': 8000,
  'free_cancel_until': freeCancelUntil,
  'cancel_notice_hours': 24,
  'reminder_lead': reminderLead,
  'attendance_requested': attendanceRequested,
  'late_reschedule_available': lateRescheduleAvailable,
  'note': null,
  'rating': null,
  'booked_by_establishment': ?bookedByEstablishment,
};
