import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// [NotificationOfferRepository] on this phone (research R9): one key per
/// account, `push.offer.<account>`, so a second phone, or another account
/// on this one, starts with no answer. The keys of spec 002 are not read:
/// those answers do not count.
class LocalNotificationOfferRepository implements NotificationOfferRepository {
  LocalNotificationOfferRepository({
    required this._accountId,
    this._preferences = SharedPreferences.getInstance,
  });

  final String? Function() _accountId;
  final Future<SharedPreferences> Function() _preferences;

  static const String prefix = 'push.offer.';

  static String keyOf(String accountId) => '$prefix$accountId';

  @override
  Future<Result<NotificationOffer>> current() => _withAccount((key) async {
    final saved = (await _preferences()).getString(key);
    return NotificationOffer.values.firstWhere(
      (offer) => offer.name == saved,
      orElse: () => NotificationOffer.never,
    );
  });

  @override
  Future<Result<void>> save(NotificationOffer offer) => _withAccount(
    (key) async => await (await _preferences()).setString(key, offer.name),
  );

  /// The session is already gone when the deletion ends, so every answer
  /// kept on this phone goes: another account here is only offered again.
  @override
  Future<Result<void>> forget() async {
    try {
      final preferences = await _preferences();
      for (final key in preferences.getKeys()) {
        if (key.startsWith(prefix)) await preferences.remove(key);
      }
      return const Success(null);
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
  }

  Future<Result<T>> _withAccount<T>(Future<T> Function(String key) body) async {
    final account = _accountId();
    if (account == null) return const Failure(UnauthenticatedFailure());
    try {
      return Success(await body(keyOf(account)));
    } on Object catch (error, stackTrace) {
      return Failure(UnexpectedFailure(cause: error, stackTrace: stackTrace));
    }
  }
}
