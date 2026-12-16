import 'dart:async';
import 'dart:convert';

import 'package:horelia_cliente/features/booking/domain/entities/booking_limit.dart';
import 'package:horelia_cliente/features/booking/domain/entities/other_appointment.dart';
import 'package:horelia_cliente/features/booking/domain/entities/price_change.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Runs a call of the agenda functions with `guardSupabase` (ADR-0019) and
/// reads the failures the way the client functions say them
/// (contracts/rpc-cliente.md, "Regras comuns"):
///
/// - `42501` is the first check of every function, "logada": without an
///   account it is [UnauthenticatedFailure], so the screen invites her to
///   sign in (flow rule 16);
/// - `not_found` is said by some functions as a rule code: it is
///   [NotFoundFailure], the same as `P0002`, never telling whether it exists
///   for someone else (FR-062);
/// - `23P01` and `slot_unavailable` already arrive as
///   `ConflictFailure(slot_unavailable)`;
/// - the `detail` of `booking_limit_reached` and `waitlist_limit_reached`
///   (the limit, a plain integer)
///   and of `client_overlap` (her other appointment) ride as the cause of
///   the failure ([BookingLimit], [OtherAppointment]). Spec 005 says the
///   overlap with the bare id; spec 008 (`fit_in_appointment`) with an
///   object `{ "appointment_id", "starts_at" }`: both are read;
/// - the `detail` of `price_changed` (the total of now, in cents) rides as
///   [PriceChange] (spec 009, US-097).
Future<Result<T>> guardAgenda<T>(FutureOr<T> Function() body) async {
  final result = await guardSupabase(body);
  return switch (result) {
    Success() => result,
    Failure(:final failure) => Failure(agendaFailure(failure)),
  };
}

/// The failure of the agenda functions as the app reads it.
AppFailure agendaFailure(AppFailure failure) => switch (failure) {
  PermissionFailure(:final cause, :final stackTrace) => UnauthenticatedFailure(
    cause: cause,
    stackTrace: stackTrace,
  ),
  ConflictFailure(code: 'not_found', :final cause, :final stackTrace) =>
    NotFoundFailure(cause: cause, stackTrace: stackTrace),
  ConflictFailure(:final code?, :final cause, :final stackTrace)
      when code == ConflictCodes.bookingLimitReached ||
          code == ConflictCodes.waitlistLimitReached =>
    switch (int.tryParse(_detail(cause))) {
      final count? when count > 0 => ConflictFailure(
        code: code,
        cause: BookingLimit(count),
        stackTrace: stackTrace,
      ),
      _ => failure,
    },
  ConflictFailure(
    code: ConflictCodes.priceChanged,
    :final cause,
    :final stackTrace,
  ) =>
    switch (int.tryParse(_detail(cause))) {
      final cents? when cents >= 0 => ConflictFailure(
        code: ConflictCodes.priceChanged,
        cause: PriceChange(Money.fromCents(cents)),
        stackTrace: stackTrace,
      ),
      _ => failure,
    },
  ConflictFailure(
    code: ConflictCodes.clientOverlap,
    :final cause,
    :final stackTrace,
  ) =>
    switch (_otherAppointmentId(cause)) {
      null => failure,
      final id => ConflictFailure(
        code: ConflictCodes.clientOverlap,
        cause: OtherAppointment(id),
        stackTrace: stackTrace,
      ),
    },
  ConflictFailure(
    code: 'waitlist_periods_required',
    :final cause,
    :final stackTrace,
  ) =>
    ValidationFailure(
      field: 'periods',
      reason: ValidationReason.required,
      cause: cause,
      stackTrace: stackTrace,
    ),
  _ => failure,
};

/// The id of her other appointment in the `detail` of `client_overlap`:
/// the bare id (spec 005) or the object of spec 008, already decoded or as
/// its JSON text. Null when there is none to read.
String? _otherAppointmentId(Object? cause) {
  if (cause is! PostgrestException) return null;
  final object = switch (cause.details) {
    final Map<Object?, Object?> map => map,
    final String text when text.trim().startsWith('{') => _decode(text) ?? {},
    _ => null,
  };
  if (object == null) {
    final id = _detail(cause);
    return id.isEmpty ? null : id;
  }
  return switch (object['appointment_id']) {
    final String id when id.trim().isNotEmpty => id.trim(),
    _ => null,
  };
}

Map<Object?, Object?>? _decode(String text) {
  try {
    final decoded = jsonDecode(text);
    return decoded is Map<Object?, Object?> ? decoded : null;
  } on FormatException {
    return null;
  }
}

/// The `detail` of a refusal of the database, trimmed; empty when there is
/// none.
String _detail(Object? cause) =>
    cause is PostgrestException ? (cause.details?.toString() ?? '').trim() : '';
