import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';

/// The permission of the browser: `default`, `granted` or `denied`.
enum PushPermission { ask, granted, denied }

/// What the panel touches of the Web Push of the browser.
abstract interface class WebPushBridge {
  /// Service worker, `PushManager` and `Notification` exist here.
  bool get supported;

  /// An iPhone or iPad.
  bool get apple;

  /// It runs from the home screen.
  bool get standalone;

  PushPermission get permission;

  /// The browser's own question.
  Future<PushPermission> requestPermission();

  /// The subscription of this browser, if any.
  Future<PushSubscriptionKeys?> current();

  /// Subscribes with the public VAPID key (base64url).
  Future<PushSubscriptionKeys> subscribe(String vapidPublicKey);

  /// Ends the subscription of this browser; its endpoint, if there was one.
  Future<String?> unsubscribe();

  /// "Chrome no computador", for the list of devices.
  String get deviceLabel;

  /// `android`, `ios` or `desktop`, for the event of T089.
  String get platform;

  /// Answers `horelia.isShowingSalon` from `push-sw.js`.
  void answerShowing(bool Function(String establishmentId) showing);
}

/// A Web Push in memory, for the tests and off the web.
class FakeWebPushBridge implements WebPushBridge {
  FakeWebPushBridge({
    this.supported = true,
    this.apple = false,
    this.standalone = false,
    this.permission = PushPermission.ask,
    this.answer = PushPermission.granted,
  });

  @override
  bool supported;

  @override
  bool apple;

  @override
  bool standalone;

  @override
  PushPermission permission;

  /// What the person answers to the browser's question.
  PushPermission answer;

  /// The subscription made, if any.
  PushSubscriptionKeys? subscription;

  /// Makes [subscribe] fail.
  bool fails = false;

  /// How many times the browser asked.
  int asked = 0;

  /// The key the last subscription used.
  String? usedKey;

  /// The last function given to [answerShowing].
  bool Function(String establishmentId)? showing;

  @override
  String get deviceLabel => 'Navegador de teste';

  @override
  String get platform => apple ? 'ios' : 'desktop';

  @override
  Future<PushPermission> requestPermission() async {
    asked++;
    return permission = answer;
  }

  @override
  Future<PushSubscriptionKeys?> current() async => subscription;

  @override
  Future<PushSubscriptionKeys> subscribe(String vapidPublicKey) async {
    if (fails) throw StateError('push service unavailable');
    usedKey = vapidPublicKey;
    return subscription = const PushSubscriptionKeys(
      endpoint: 'https://push.example/test-endpoint',
      p256dh: 'p256dh-test',
      auth: 'auth-test',
    );
  }

  @override
  Future<String?> unsubscribe() async {
    final endpoint = subscription?.endpoint;
    subscription = null;
    return endpoint;
  }

  @override
  void answerShowing(bool Function(String establishmentId) showing) =>
      this.showing = showing;
}
