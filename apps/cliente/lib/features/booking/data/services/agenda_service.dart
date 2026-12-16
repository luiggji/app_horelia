import 'package:supabase_flutter/supabase_flutter.dart';

/// Calls one Postgres function of the Data API and returns its decoded JSON.
typedef AgendaRpc = Future<Object?> Function(
  String function,
  Map<String, Object?> params,
);

/// The agenda functions the app of the client calls (spec 005,
/// contracts/rpc-cliente.md): free times, booking, her appointments and the
/// waitlist. It only wraps them; the repositories read the answers and turn
/// the errors into failures (`guardSupabase`, ADR-0019). Every rule is the
/// database's (flow rule 17).
class AgendaService {
  /// The service over [_rpc]; tests pass a fake server.
  AgendaService(this._rpc, {required this._accountId, required this._mediaUrl});

  /// The service over the Supabase client.
  factory AgendaService.supabase(SupabaseClient client) => AgendaService(
    (function, params) => client.rpc<Object?>(function, params: params),
    accountId: () => client.auth.currentUser?.id,
    mediaUrl: (path) =>
        client.storage.from(mediaBucket).getPublicUrl(path.trim()),
  );

  /// The public bucket of the photos of the catalog (spec 004,
  /// contracts/policies.md).
  static const String mediaBucket = 'catalog-media';

  final AgendaRpc _rpc;
  final String? Function() _accountId;
  final String Function(String path) _mediaUrl;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// The address of a photo of the catalog from its path in the bucket.
  String mediaUrl(String path) => _mediaUrl(path);

  /// `get_availability_month`.
  Future<Object?> availabilityMonth({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required int year,
    required int month,
  }) => _rpc('get_availability_month', {
    'p_establishment_id': establishmentId,
    'p_lines': lines,
    'p_year': year,
    'p_month': month,
  });

  /// `get_available_slots`; [date] is `YYYY-MM-DD` in the place.
  Future<Object?> availableSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required String date,
  }) => _rpc('get_available_slots', {
    'p_establishment_id': establishmentId,
    'p_lines': lines,
    'p_date': date,
  });

  /// `get_nearest_slots`; [aroundUtc] is sent in UTC with `Z`.
  Future<Object?> nearestSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime aroundUtc,
    required int limit,
  }) => _rpc('get_nearest_slots', {
    'p_establishment_id': establishmentId,
    'p_lines': lines,
    'p_around': aroundUtc.toUtc().toIso8601String(),
    'p_limit': limit,
  });

  /// `book_appointment`.
  Future<Object?> bookAppointment({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime startsAtUtc,
    required String requestId,
    String? note,
    String? waitlistEntryId,
    int? expectedTotalCents,
  }) => _rpc('book_appointment', {
    'p_establishment_id': establishmentId,
    'p_lines': lines,
    'p_starts_at': startsAtUtc.toUtc().toIso8601String(),
    'p_request_id': requestId,
    'p_note': note,
    'p_waitlist_entry_id': waitlistEntryId,
    'p_expected_total_cents': expectedTotalCents,
  });

  /// `join_waitlist`; [dates] are `YYYY-MM-DD` in the place and [periods]
  /// are `morning`, `afternoon` or `evening`.
  Future<Object?> joinWaitlist({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required List<String> dates,
    required List<String> periods,
  }) => _rpc('join_waitlist', {
    'p_establishment_id': establishmentId,
    'p_lines': lines,
    'p_dates': dates,
    'p_periods': periods,
  });

  /// `leave_waitlist`.
  Future<Object?> leaveWaitlist(String entryId) =>
      _rpc('leave_waitlist', {'p_entry_id': entryId});

  /// `list_my_appointments`; [scope] is `upcoming` or `past`.
  Future<Object?> listMyAppointments(String scope) =>
      _rpc('list_my_appointments', {'p_scope': scope});

  /// `get_my_appointment`.
  Future<Object?> myAppointment(String appointmentId) =>
      _rpc('get_my_appointment', {'p_appointment_id': appointmentId});

  /// `confirm_attendance`.
  Future<Object?> confirmAttendance(String appointmentId) =>
      _rpc('confirm_attendance', {'p_appointment_id': appointmentId});

  /// `cancel_appointment`; [reason] is a value of `public.cancel_reason`.
  Future<Object?> cancelAppointment(
    String appointmentId, {
    required bool acceptLate,
    String? reason,
  }) => _rpc('cancel_appointment', {
    'p_appointment_id': appointmentId,
    'p_reason': reason,
    'p_accept_late': acceptLate,
  });

  /// `get_reschedule_month`.
  Future<Object?> rescheduleMonth(
    String appointmentId, {
    required int year,
    required int month,
  }) => _rpc('get_reschedule_month', {
    'p_appointment_id': appointmentId,
    'p_year': year,
    'p_month': month,
  });

  /// `get_reschedule_slots`; [date] is `YYYY-MM-DD` in the place.
  Future<Object?> rescheduleSlots(String appointmentId, String date) => _rpc(
    'get_reschedule_slots',
    {'p_appointment_id': appointmentId, 'p_date': date},
  );

  /// `reschedule_appointment`.
  Future<Object?> rescheduleAppointment(
    String appointmentId, {
    required DateTime startsAtUtc,
    required bool acceptLate,
  }) => _rpc('reschedule_appointment', {
    'p_appointment_id': appointmentId,
    'p_starts_at': startsAtUtc.toUtc().toIso8601String(),
    'p_accept_late': acceptLate,
  });

  /// `set_appointment_reminder`; [lead] is a value of
  /// `public.reminder_lead`.
  Future<Object?> setAppointmentReminder(String appointmentId, String lead) =>
      _rpc('set_appointment_reminder', {
        'p_appointment_id': appointmentId,
        'p_lead': lead,
      });
}
