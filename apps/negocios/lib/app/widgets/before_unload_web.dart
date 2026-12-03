import 'dart:js_interop';

@JS('addEventListener')
external void _addEventListener(String type, JSFunction listener);

@JS('removeEventListener')
external void _removeEventListener(String type, JSFunction listener);

/// The part of the browser's `BeforeUnloadEvent` the app touches.
extension type _BeforeUnloadEvent._(JSObject _) implements JSObject {
  external void preventDefault();
  external String get returnValue;
  external set returnValue(String value);
}

/// Makes the browser ask before closing or reloading the page, with its
/// own words (browsers no longer show a text of the site). Returns how to
/// stop asking.
void Function() askBeforeUnload() {
  final listener = ((_BeforeUnloadEvent event) {
    event
      ..preventDefault()
      ..returnValue = '';
  }).toJS;
  _addEventListener('beforeunload', listener);
  return () => _removeEventListener('beforeunload', listener);
}
