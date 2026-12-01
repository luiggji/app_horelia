/// The two categories of the notifications in the settings of Android
/// (FR-009).
enum PushCategory {
  /// "Seus horários": reminders and cancellations.
  appointments,

  /// "Vagas da lista de espera".
  waitlist,
}

/// A notification as the phone shows it (research R2, R18).
typedef PushDisplay = ({
  /// With [tag], who the notification is in the tray: the same pair takes
  /// the place of the one before (P2).
  int id,
  String tag,
  PushCategory category,
  String title,
  String body,

  /// The tray takes it away by itself after this (P3).
  Duration timeoutAfter,

  /// What a tap needs: `notification_id`, `kind`, `device_id` and the ids.
  Map<String, String> payload,
});

/// The notifications of the phone (`flutter_local_notifications`) and its
/// permission, without any rule. The implementation comes with the packages
/// (T037, T041), after the test on the phone (T002).
abstract interface class LocalNotificationsService {
  /// Whether the phone asks for the permission to show notifications
  /// (Android 13 or newer). Older ones have it from the install.
  Future<bool> asksPermission();

  /// Whether the phone shows the notifications of Horélia now.
  Future<bool> areEnabled();

  /// Asks the phone; true when she allowed.
  Future<bool> requestPermission();

  /// Shows [notification], with the importance of its category, the small
  /// icon of the brand, the colour `raspberry` and private visibility.
  Future<void> show(PushDisplay notification);

  /// Clears every notification of Horélia from the tray.
  Future<void> cancelAll();

  /// The payload of the notification that opened the app, if one did.
  Future<Map<String, String>?> launchPayload();

  /// The payload of each tap with the app open or in the background.
  Stream<Map<String, String>> taps();
}
