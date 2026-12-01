import 'package:shared_preferences/shared_preferences.dart';

/// What this phone keeps for push (spec 006, contracts/app.md): the id of
/// the device of the account signed in (`push.device_id`), the removal of
/// the code of a signed-out account still to do (`push.pending_token_delete`)
/// and whether the phone already asked for the permission. Never the code
/// of the device. Read again before each use: the handler of the background
/// runs in another isolate.
class PushDeviceStore {
  PushDeviceStore({this._preferences = SharedPreferences.getInstance});

  final Future<SharedPreferences> Function() _preferences;

  static const String deviceIdKey = 'push.device_id';
  static const String pendingTokenDeleteKey = 'push.pending_token_delete';
  static const String permissionAskedKey = 'push.permission_asked';

  Future<SharedPreferences> _fresh() async {
    final preferences = await _preferences();
    await preferences.reload();
    return preferences;
  }

  Future<String?> deviceId() async => (await _fresh()).getString(deviceIdKey);

  Future<void> saveDeviceId(String id) async {
    await (await _preferences()).setString(deviceIdKey, id);
  }

  Future<void> clearDeviceId() async {
    await (await _preferences()).remove(deviceIdKey);
  }

  Future<bool> pendingTokenDelete() async =>
      (await _fresh()).getBool(pendingTokenDeleteKey) ?? false;

  Future<void> setPendingTokenDelete({required bool pending}) async {
    final preferences = await _preferences();
    if (pending) {
      await preferences.setBool(pendingTokenDeleteKey, true);
    } else {
      await preferences.remove(pendingTokenDeleteKey);
    }
  }

  Future<bool> permissionAsked() async =>
      (await _fresh()).getBool(permissionAskedKey) ?? false;

  Future<void> markPermissionAsked() async {
    await (await _preferences()).setBool(permissionAskedKey, true);
  }
}
