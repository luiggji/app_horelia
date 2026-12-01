import 'dart:async';
import 'dart:js_interop';

@JS('addEventListener')
external void _addEventListener(String type, JSFunction listener);

@JS('removeEventListener')
external void _removeEventListener(String type, JSFunction listener);

/// The part of the browser's `StorageEvent` the app reads.
extension type _StorageEvent._(JSObject _) implements JSObject {
  external String? get key;
}

/// The `storage` event of the window: the browser fires it in every other
/// tab of the same site when one tab changes its `localStorage`, never in
/// the tab that made the change.
Stream<String?> otherTabStorageChanges() {
  JSFunction? listener;
  late final StreamController<String?> controller;
  controller = StreamController<String?>.broadcast(
    onListen: () {
      final added = ((_StorageEvent event) => controller.add(event.key)).toJS;
      listener = added;
      _addEventListener('storage', added);
    },
    onCancel: () {
      final added = listener;
      if (added != null) _removeEventListener('storage', added);
      listener = null;
    },
  );
  return controller.stream;
}
