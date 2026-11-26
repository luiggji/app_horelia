import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the device keeps about the entry (spec 003, contracts/app.md, "O que
/// fica no aparelho"; research R15 and R16).
///
/// The plain preferences hold only marks that identify nobody: that the app
/// already opened, the guest choice and the method of the last sign-in. The
/// mark "sign-up complete", with the id of the account it belongs to, stays
/// in secure storage next to the session.
class DeviceEntryStore {
  DeviceEntryStore({required this._preferences, required this._secure});

  final SharedPreferences _preferences;
  final SecureValueStore _secure;

  /// The app already opened since it was installed.
  static const String installedKey = 'horelia.installed';

  /// `guest` after "Continuar como convidada"; absent otherwise.
  static const String entryChoiceKey = 'horelia.entry_choice';

  /// `google`, `apple` or `email_code`, for the "Último acesso" badge.
  static const String lastSignInMethodKey = 'horelia.last_sign_in_method';

  /// The last searches of Descobrir (spec 004, FR-043), kept by the
  /// `RecentSearchesStore`. Personal data of whoever used the phone: they go
  /// when the session ends here, and when the account is deleted.
  static const String recentSearchesKey = 'horelia.recent_searches';

  /// In secure storage: the id of the account whose sign-up is complete.
  static const String completedProfileKey = 'horelia.profile_complete_for';

  static const String _guest = 'guest';

  static const Map<SignInMethod, String> _methodNames = {
    SignInMethod.google: 'google',
    SignInMethod.apple: 'apple',
    SignInMethod.emailCode: 'email_code',
  };

  /// Runs before Supabase starts. On the first opening after installing, it
  /// erases secure storage, because the iPhone Keychain outlives the app
  /// (research R15): a reinstall starts on the entry screen, as on Android.
  Future<void> prepareFirstOpening() async {
    if (_preferences.getBool(installedKey) ?? false) return;
    await _secure.clear();
    await _preferences.setBool(installedKey, true);
  }

  /// Whether she chose to go on as a guest on this device.
  bool get isGuest => _preferences.getString(entryChoiceKey) == _guest;

  /// "Continuar como convidada", kept for the next opening.
  Future<void> markGuest() => _preferences.setString(entryChoiceKey, _guest);

  /// Forgets the guest choice: the next opening shows the entry screen.
  Future<void> clearEntryChoice() => _preferences.remove(entryChoiceKey);

  /// The method of the last sign-in on this device, if any.
  SignInMethod? get lastSignInMethod {
    final name = _preferences.getString(lastSignInMethodKey);
    for (final entry in _methodNames.entries) {
      if (entry.value == name) return entry.key;
    }
    return null;
  }

  /// Keeps [method] for the "Último acesso" badge.
  Future<void> saveLastSignInMethod(SignInMethod method) =>
      _preferences.setString(lastSignInMethodKey, _methodNames[method]!);

  /// Forgets the method of the last sign-in (after deleting the account).
  Future<void> clearLastSignInMethod() =>
      _preferences.remove(lastSignInMethodKey);

  /// Whether the sign-up of [accountId] is complete on this device. A mark of
  /// another account does not count.
  Future<bool> hasCompletedProfile(String accountId) async =>
      await _secure.read(completedProfileKey) == accountId;

  /// Marks the sign-up of [accountId] as complete.
  Future<void> markCompletedProfile(String accountId) =>
      _secure.write(completedProfileKey, accountId);

  /// Forgets what the person left on this device besides the entry marks:
  /// the recent searches (signing out, deleting, a session ended; spec 003,
  /// FR-030 and research R16).
  Future<void> clearPersonalData() => _preferences.remove(recentSearchesKey);

  /// Forgets the sign-up mark (signing out, deleting, a session ended).
  Future<void> clearCompletedProfile() => _secure.delete(completedProfileKey);
}
