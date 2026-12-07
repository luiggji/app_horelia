import 'package:horelia_data/src/session/secure_storage.dart';
import 'package:horelia_data/src/session/tab_store.dart';
import 'package:horelia_data/src/session/tab_store_base.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

export 'package:horelia_data/src/session/tab_store_base.dart';

/// Keeps the Supabase session in the browser tab (`sessionStorage`), for
/// "Este é o computador do salão" (spec 010, FR-028, ADR-0038, P2-A):
/// closing the tab ends the session, and another tab asks for the sign-in
/// again. A tab opened by `window.open` from this one gets a copy (HTML
/// rule, T006 (c)), so the panel never opens itself in a new tab.
class BrowserSessionStorage extends LocalStorage {
  /// Creates the storage over [store]; by default the `sessionStorage` of
  /// this tab (in memory off the web).
  BrowserSessionStorage([TabStore? store])
    : _store = store ?? currentTabStore();

  /// The key of the stored session, the same as the secure storage.
  static const String sessionKey = SecureSessionStorage.sessionKey;

  final TabStore _store;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => _store.read(sessionKey) != null;

  @override
  Future<String?> accessToken() async => _store.read(sessionKey);

  @override
  Future<void> persistSession(String persistSessionString) async =>
      _store.write(sessionKey, persistSessionString);

  @override
  Future<void> removePersistedSession() async => _store.remove(sessionKey);
}

/// The session storage of Horélia Negócios: the secure storage of the
/// browser (`localStorage`, ADR-0031) by default, or the tab
/// ([BrowserSessionStorage]) on the salon computer (spec 010, FR-028).
///
/// The app picks the place before the sign-in with [useSharedDevice]; a
/// session already kept moves to the new place, so it is never in both. At
/// start, a session in the tab means the salon computer. Signing out clears
/// both places.
class PanelSessionStorage extends LocalStorage {
  /// Creates the storage over the two places.
  PanelSessionStorage({LocalStorage? device, LocalStorage? tab})
    : _device = device ?? SecureSessionStorage(),
      _tab = tab ?? BrowserSessionStorage();

  final LocalStorage _device;
  final LocalStorage _tab;

  bool _sharedDevice = false;

  /// True when the session lives in the tab (the salon computer).
  bool get sharedDevice => _sharedDevice;

  LocalStorage get _current => _sharedDevice ? _tab : _device;

  LocalStorage get _other => _sharedDevice ? _device : _tab;

  @override
  Future<void> initialize() async {
    await _device.initialize();
    await _tab.initialize();
    _sharedDevice = await _tab.hasAccessToken();
  }

  /// Keeps the session in the tab ([shared] true) or in the browser. A
  /// session already kept moves along.
  Future<void> useSharedDevice({required bool shared}) async {
    if (shared == _sharedDevice) return;
    final kept = await _current.accessToken();
    _sharedDevice = shared;
    if (kept != null) await _current.persistSession(kept);
    await _other.removePersistedSession();
  }

  @override
  Future<bool> hasAccessToken() => _current.hasAccessToken();

  @override
  Future<String?> accessToken() => _current.accessToken();

  @override
  Future<void> persistSession(String persistSessionString) async {
    await _current.persistSession(persistSessionString);
    // A session is never in both places.
    await _other.removePersistedSession();
  }

  @override
  Future<void> removePersistedSession() async {
    await _device.removePersistedSession();
    await _tab.removePersistedSession();
  }
}
