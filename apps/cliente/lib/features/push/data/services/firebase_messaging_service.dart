/// The push service on this phone (Firebase Cloud Messaging), without any
/// rule (spec 006, contracts/app.md). The implementation over
/// `firebase_messaging` comes with the packages (T037, T041), after the
/// test on the phone (T002); the app codes against this.
abstract interface class FirebaseMessagingService {
  /// The code of this installation; null when the service cannot give one.
  Future<String?> token();

  /// Removes the code of this installation from the service.
  Future<void> deleteToken();

  /// A new code, when the service changes it.
  Stream<String> tokenRefreshes();

  /// The `data` of each message that arrives with the app open.
  Stream<Map<String, Object?>> foregroundMessages();
}
