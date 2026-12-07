import 'package:flutter/foundation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/observability_config.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// Product events and feature flags (PostHog). Events carry no personal data:
/// names of screens and actions, never a name, e-mail or phone (ADR-0023).
abstract interface class Analytics {
  /// Records [event], such as `booking_confirmed`.
  Future<void> track(String event, {Map<String, Object>? properties});

  /// Whether the feature [flag] is on for this person.
  Future<bool> isFeatureEnabled(String flag);

  /// Links the next events to [accountId], the id of the account and
  /// nothing else (spec 003, research R19).
  Future<void> identify(String accountId);

  /// Forgets who is using the app: after signing out, deleting the account
  /// or a session the server ended.
  Future<void> reset();
}

final RegExp _eventCode = RegExp(r'^[a-z0-9_]{1,64}$');

/// The kind of [failure] as an event property (`sign_in_failed`; spec 003,
/// contracts/app.md): a short name, never the message, which may carry the
/// e-mail.
String failureEventName(AppFailure failure) => switch (failure) {
  NetworkFailure() => 'network',
  ValidationFailure(reason: ValidationReason.invalidCode) => 'invalid_code',
  ValidationFailure() => 'validation',
  // Only a short snake_case code of our own functions; anything else could
  // be a message with personal data.
  ConflictFailure(:final code?) when _eventCode.hasMatch(code) => code,
  ConflictFailure() => 'conflict',
  UnauthenticatedFailure() => 'unauthenticated',
  PermissionFailure() => 'permission',
  NotFoundFailure() => 'not_found',
  ServerFailure() => 'server',
  _ => 'unexpected',
};

/// Used when PostHog has no key, on the web preview and in tests: records
/// nothing and keeps every flag off.
class DisabledAnalytics implements Analytics {
  const DisabledAnalytics();

  @override
  Future<void> track(String event, {Map<String, Object>? properties}) async {}

  @override
  Future<bool> isFeatureEnabled(String flag) async => false;

  @override
  Future<void> identify(String accountId) async {}

  @override
  Future<void> reset() async {}
}

/// [Analytics] backed by PostHog.
class PostHogAnalytics implements Analytics {
  PostHogAnalytics(this._posthog);

  final Posthog _posthog;

  @override
  Future<void> track(String event, {Map<String, Object>? properties}) =>
      _posthog.capture(eventName: event, properties: properties);

  @override
  Future<bool> isFeatureEnabled(String flag) => _posthog.isFeatureEnabled(flag);

  @override
  Future<void> identify(String accountId) =>
      _posthog.identify(userId: accountId);

  @override
  Future<void> reset() => _posthog.reset();
}

/// PostHog without personal data: a person profile only after sign-in
/// (identified with the account id, never contact data) and no session
/// replay.
PostHogConfig posthogConfig(ObservabilityConfig config) =>
    PostHogConfig(config.posthogKey)
      ..host = config.posthogHost
      ..personProfiles = PostHogPersonProfiles.identifiedOnly
      ..sessionReplay = false
      ..captureApplicationLifecycleEvents = true;

/// Starts PostHog when it has a key and the app is not the web preview, which
/// would need the PostHog script in `web/index.html`.
Future<Analytics> startAnalytics(
  ObservabilityConfig config, {
  Posthog? posthog,
  bool isWeb = kIsWeb,
}) async {
  if (!config.posthogEnabled || isWeb) return const DisabledAnalytics();
  final client = posthog ?? Posthog();
  await client.setup(posthogConfig(config));
  return PostHogAnalytics(client);
}

/// Where "Marcar" was opened (spec 008, `salon_booking_started`).
enum SalonBookingEntry {
  /// The agenda (NGW-03).
  agenda,

  /// The record of a client (NGW-25).
  record,
}

/// The events of booking for the client and of the client records (spec
/// 008, contracts/app.md, "Medição"). Each takes only flags, counts and
/// short codes, so a name, a phone, a note or an id can never be sent
/// (FR-037, ADR-0023).
abstract final class SalonBookingEvents {
  /// "Marcar" opened.
  static Future<void> started(Analytics analytics, SalonBookingEntry entry) =>
      analytics.track(
        'salon_booking_started',
        properties: {'entry': entry.name},
      );

  /// Booked; [duration] from opening "Marcar" to the answer (SC-001).
  static Future<void> done(
    Analytics analytics, {
    required bool fitIn,
    required bool newClient,
    required Duration duration,
  }) => analytics.track(
    'salon_booking_done',
    properties: {
      'fit_in': fitIn,
      'new_client': newClient,
      'duration_ms': duration.inMilliseconds,
    },
  );

  /// The database refused the booking; only the kind of [failure].
  static Future<void> refused(Analytics analytics, AppFailure failure) =>
      analytics.track(
        'salon_booking_refused',
        properties: {'code': failureEventName(failure)},
      );

  /// Rescheduled by the salon.
  static Future<void> rescheduled(
    Analytics analytics, {
    required bool staffChanged,
  }) => analytics.track(
    'salon_reschedule_done',
    properties: {'staff_changed': staffChanged},
  );

  /// A client record opened.
  static Future<void> recordOpened(Analytics analytics) =>
      analytics.track('client_record_opened');

  /// The note of a record saved.
  static Future<void> noteSaved(Analytics analytics) =>
      analytics.track('client_note_saved');

  /// A merge asked to the client.
  static Future<void> mergeRequested(Analytics analytics) =>
      analytics.track('client_merge_requested');
}
