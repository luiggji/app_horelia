import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:horelia_negocios/app/web/install_base.dart';
import 'package:web/web.dart' as web;

/// The install bridge of this page; it listens from the first call, so it
/// is created when the app starts.
InstallBridge currentInstallBridge() => _bridge;

final InstallBridge _bridge = _WebInstallBridge();

/// `BeforeInstallPromptEvent`, only in Chrome and Edge.
extension type _InstallEvent._(JSObject _) implements web.Event {
  external JSPromise<JSAny?> prompt();
  external JSPromise<_Choice> get userChoice;
}

extension type _Choice._(JSObject _) implements JSObject {
  external String get outcome;
}

class _WebInstallBridge implements InstallBridge {
  _WebInstallBridge() {
    web.window
      ..addEventListener(
        'beforeinstallprompt',
        ((web.Event event) {
          // Keep it for the suggestion of the panel instead of the
          // browser's own bar.
          event.preventDefault();
          _event = event as _InstallEvent;
          _changes.add(null);
        }).toJS,
      )
      ..addEventListener(
        'appinstalled',
        ((web.Event _) {
          _event = null;
          _installed.add(null);
          _changes.add(null);
        }).toJS,
      );
  }

  final StreamController<void> _changes = StreamController<void>.broadcast();
  final StreamController<void> _installed = StreamController<void>.broadcast();
  _InstallEvent? _event;

  @override
  bool get canPrompt => _event != null;

  @override
  bool get standalone {
    final navigator = web.window.navigator as JSObject;
    final apple = navigator.getProperty<JSAny?>('standalone'.toJS);
    return web.window.matchMedia('(display-mode: standalone)').matches ||
        (apple.isA<JSBoolean>() && (apple! as JSBoolean).toDart);
  }

  @override
  bool get apple {
    final agent = web.window.navigator.userAgent;
    return agent.contains('iPhone') ||
        agent.contains('iPad') ||
        // An iPad asks for the desktop site and says "Macintosh".
        (agent.contains('Macintosh') &&
            web.window.navigator.maxTouchPoints > 1);
  }

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Stream<void> get installed => _installed.stream;

  @override
  Future<bool> prompt() async {
    final event = _event;
    if (event == null) return false;
    _event = null;
    try {
      await event.prompt().toDart;
      final choice = await event.userChoice.toDart;
      return choice.outcome == 'accepted';
    } on Object {
      return false;
    }
  }
}
