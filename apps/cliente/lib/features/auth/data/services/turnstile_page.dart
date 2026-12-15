import 'dart:async';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// The `turnstile.html` page published with Horélia Negócios (ADR-0039),
/// the external source of the entry check. It answers through the
/// `TurnstileBridge` channel with `{"token": …}` or `{"error": …}`.
abstract interface class TurnstilePage {
  /// What the page says, as the raw JSON it posts.
  Stream<String> get messages;

  /// Loads [page] (the address with `?sitekey=`), starting a new check.
  Future<void> open(Uri page);

  /// Leaves the page, so a check that ended says nothing more.
  Future<void> close();
}

/// [TurnstilePage] in a `WebView` (`webview_flutter`, ADR-0039): the screen
/// that hosts the check shows [controller] in a 1 × 1 frame, or in a sheet
/// when the check asks something of her.
class WebViewTurnstilePage implements TurnstilePage {
  WebViewTurnstilePage({WebViewController? controller})
    : controller = controller ?? WebViewController();

  /// The name of the channel the page posts to (`turnstile.js`).
  static const String channel = 'TurnstileBridge';

  /// The host of the widget of Cloudflare, the only other place the page
  /// may take the main frame to.
  static const String challengeHost = 'challenges.cloudflare.com';

  /// The web view of the page, for the frame on the screen.
  final WebViewController controller;

  final StreamController<String> _messages =
      StreamController<String>.broadcast();

  Future<void>? _ready;
  Uri? _page;

  @override
  Stream<String> get messages => _messages.stream;

  Future<void> _configure() async {
    await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    await controller.setBackgroundColor(Colors.transparent);
    await controller.addJavaScriptChannel(
      channel,
      onMessageReceived: (message) => _messages.add(message.message),
    );
    await controller.setNavigationDelegate(
      NavigationDelegate(
        onNavigationRequest: (request) =>
            allows(
              _page,
              Uri.tryParse(request.url),
              mainFrame: request.isMainFrame,
            )
            ? NavigationDecision.navigate
            : NavigationDecision.prevent,
        // Without a connection the page itself does not load: the check
        // fails now instead of waiting for the time limit.
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) {
            _messages.add('{"error":"load_failed"}');
          }
        },
      ),
    );
  }

  /// Whether the main frame may go to [target]: only the page itself, the
  /// widget of Cloudflare and the blank page. Frames inside the page are
  /// the widget's own.
  @visibleForTesting
  static bool allows(Uri? page, Uri? target, {required bool mainFrame}) {
    if (!mainFrame) return true;
    if (target == null) return false;
    if (target.toString() == 'about:blank') return true;
    if (target.scheme == 'https' && target.host == challengeHost) return true;
    return page != null &&
        target.scheme == page.scheme &&
        target.host == page.host &&
        target.port == page.port &&
        target.path == page.path;
  }

  @override
  Future<void> open(Uri page) async {
    _page = page;
    await (_ready ??= _configure());
    await controller.loadRequest(page);
  }

  @override
  Future<void> close() async {
    await (_ready ??= _configure());
    await controller.loadRequest(Uri.parse('about:blank'));
  }
}
