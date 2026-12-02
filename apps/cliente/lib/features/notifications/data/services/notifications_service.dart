import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The notification functions the app of the client calls (spec 005,
/// contracts/rpc-cliente.md, "Avisos e preferência"). It only wraps them;
/// the repository reads the answers and turns the errors into failures.
class NotificationsService {
  /// The service over [_rpc]; tests pass a fake server.
  NotificationsService(this._rpc, {required this._accountId});

  /// The service over the Supabase client.
  factory NotificationsService.supabase(SupabaseClient client) =>
      NotificationsService(
        (function, params) => client.rpc<Object?>(function, params: params),
        accountId: () => client.auth.currentUser?.id,
      );

  final AgendaRpc _rpc;
  final String? Function() _accountId;

  /// The account of the session; null for a guest.
  String? get accountId => _accountId();

  /// `list_my_notifications`, newest first; [beforeUtc] pages back.
  Future<Object?> list({int limit = 50, DateTime? beforeUtc}) => _rpc(
    'list_my_notifications',
    {'p_limit': limit, 'p_before': beforeUtc?.toUtc().toIso8601String()},
  );

  /// `count_my_unread_notifications`.
  Future<Object?> unreadCount() =>
      _rpc('count_my_unread_notifications', const {});

  /// `mark_notification_read`.
  Future<Object?> markRead(String notificationId) =>
      _rpc('mark_notification_read', {'p_notification_id': notificationId});

  /// `mark_all_notifications_read`.
  Future<Object?> markAllRead() =>
      _rpc('mark_all_notifications_read', const {});

  /// `get_notification_preferences`.
  Future<Object?> preferences() =>
      _rpc('get_notification_preferences', const {});

  /// `save_notification_preferences`; [lead] is a value of
  /// `public.reminder_lead`.
  Future<Object?> savePreferences(String lead) =>
      _rpc('save_notification_preferences', {'p_reminder_lead': lead});

  /// `set_notification_preference`: one switch; [key] is
  /// `waitlist_opening`, `push`, `email` or `review_invitation`.
  Future<Object?> setPreference(String key, {required bool value}) =>
      _rpc('set_notification_preference', {'p_key': key, 'p_value': value});

  /// `get_notification_channels`.
  Future<Object?> channels() => _rpc('get_notification_channels', const {});

  /// `get_waitlist_offer`.
  Future<Object?> waitlistOffer(String notificationId) =>
      _rpc('get_waitlist_offer', {'p_notification_id': notificationId});
}
