import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

@JS('turnstile')
external _Turnstile? get _turnstile;

extension type _Turnstile._(JSObject _) implements JSObject {
  external String render(web.HTMLElement container, JSObject options);
  external void reset(String widgetId);
  external void remove(String widgetId);
}

const String _script =
    'https://challenges.cloudflare.com/turnstile/v0/api.js?render=explicit';

Completer<void>? _loading;

/// Loads the script of the check once (allowed by the CSP of ADR-0031).
Future<void> _load() {
  final loading = _loading;
  if (loading != null) return loading.future;
  final completer = _loading = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = _script
    ..async = true
    ..defer = true
    ..onload = ((web.Event _) => completer.complete()).toJS
    ..onerror = ((web.Event _) {
      _loading = null;
      completer.completeError(StateError('turnstile'));
    }).toJS;
  web.document.head!.append(script);
  return completer.future;
}

/// The Turnstile box in managed mode, invisible almost always (ADR-0039):
/// the challenge takes room only when it needs her ([visible]).
class HumanCheckFrame extends StatefulWidget {
  const HumanCheckFrame({
    required this.siteKey,
    required this.round,
    required this.onToken,
    required this.onChallenge,
    required this.onError,
    required this.onExpired,
    this.visible = false,
    super.key,
  });

  final String siteKey;
  final int round;
  final ValueChanged<String> onToken;
  final VoidCallback onChallenge;
  final VoidCallback onError;
  final VoidCallback onExpired;
  final bool visible;

  @override
  State<HumanCheckFrame> createState() => _HumanCheckFrameState();
}

class _HumanCheckFrameState extends State<HumanCheckFrame> {
  String? _widgetId;

  @override
  void didUpdateWidget(HumanCheckFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = _widgetId;
    if (oldWidget.round != widget.round && id != null) {
      _turnstile?.reset(id);
    }
  }

  @override
  void dispose() {
    final id = _widgetId;
    if (id != null) _turnstile?.remove(id);
    super.dispose();
  }

  Future<void> _render(Object element) async {
    try {
      await _load();
    } on Object {
      widget.onError();
      return;
    }
    final turnstile = _turnstile;
    if (!mounted || turnstile == null) {
      widget.onError();
      return;
    }
    final options = JSObject()
      ..setProperty('sitekey'.toJS, widget.siteKey.toJS)
      ..setProperty('appearance'.toJS, 'interaction-only'.toJS)
      ..setProperty('language'.toJS, 'pt-br'.toJS)
      ..setProperty('theme'.toJS, 'light'.toJS)
      ..setProperty(
        'callback'.toJS,
        ((JSString token) => widget.onToken(token.toDart)).toJS,
      )
      ..setProperty('error-callback'.toJS, (() => widget.onError()).toJS)
      ..setProperty('expired-callback'.toJS, (() => widget.onExpired()).toJS)
      ..setProperty(
        'before-interactive-callback'.toJS,
        (() => widget.onChallenge()).toJS,
      );
    _widgetId = turnstile.render(element as web.HTMLElement, options);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    // The widget of Turnstile is 300 × 65; it only takes room when it asks.
    height: widget.visible ? 72 : 1,
    child: HtmlElementView.fromTagName(
      tagName: 'div',
      onElementCreated: (element) => unawaited(_render(element)),
    ),
  );
}
