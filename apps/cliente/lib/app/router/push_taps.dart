import 'dart:async';

import 'package:horelia_cliente/app/observability/analytics.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/push/data/mappers/push_message_mapper.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_tap.dart';
import 'package:horelia_core/horelia_core.dart';

/// Where a tap on a notification leads (spec 006, FR-025 to FR-028,
/// research R10): the typed route of what it is about, marked
/// `from=push`. The screens there check the id against the data and handle
/// what does not exist, is cancelled, is past or is no longer hers (flow
/// rule 15), and invite a guest to sign in and come back (rule 16).
class PushTapOpener {
  PushTapOpener({
    required this._notifications,
    this._analytics = const DisabledAnalytics(),
    this._clock = const SystemClock(),
    this.repeatWindow = const Duration(seconds: 2),
  });

  final NotificationsRepository _notifications;
  final Analytics _analytics;
  final Clock _clock;

  /// A second tap on the same notification in this time opens nothing.
  final Duration repeatWindow;

  String? _lastId;
  DateTime? _lastAt;

  /// The location to go to for [tap]; null for a repeated tap.
  ///
  /// A notification of another account opens Início and shows nothing of
  /// it (FR-026). Otherwise the notice is marked as read without waiting
  /// (a failure holds nothing) and `push_opened` is counted, with the kind
  /// only.
  String? locationOf(PushTap tap) {
    final now = _clock.nowUtc();
    final last = _lastAt;
    if (_lastId == tap.notificationId &&
        last != null &&
        now.difference(last) < repeatWindow) {
      return null;
    }
    _lastId = tap.notificationId;
    _lastAt = now;
    if (!tap.forThisAccount) return const HomeRoute().location;
    unawaited(_notifications.markRead(tap.notificationId));
    unawaited(
      _analytics.track(
        'push_opened',
        properties: {'kind': PushMessageMapper.kindName(tap.kind)},
      ),
    );
    final appointmentId = tap.appointmentId;
    return switch (tap.kind) {
      PushKind.appointmentReminder ||
      PushKind.appointmentCancelled ||
      PushKind.appointmentBookedByEstablishment ||
      PushKind.appointmentRescheduledByEstablishment =>
        appointmentId == null
            ? const AppointmentsRoute().location
            : AppointmentRoute(id: appointmentId, from: from).location,
      PushKind.waitlistOpening => NotificationsRoute(
        offer: tap.notificationId,
        from: from,
      ).location,
      PushKind.reviewInvitation =>
        appointmentId == null
            ? const AppointmentsRoute(past: true).location
            : ReviewRoute(id: appointmentId, from: from).location,
      // The request of the salon (CLI-47); without it, the list of
      // notifications, where the notice is.
      PushKind.clientMergeRequest => switch (tap.mergeRequestId) {
        final requestId? => MergeRequestRoute(
          requestId: requestId,
          from: from,
        ).location,
        null => const NotificationsRoute(from: from).location,
      },
    };
  }

  /// The mark of the routes opened by a notification.
  static const String from = 'push';
}
