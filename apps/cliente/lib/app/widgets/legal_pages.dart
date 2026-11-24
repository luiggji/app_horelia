import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/config/account_config.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/profile/ui/views/profile_topic_view.dart';
import 'package:url_launcher/url_launcher.dart';

/// The two legal pages of the Horélia.
enum LegalPage {
  /// Termos de Uso.
  terms,

  /// Política de Privacidade.
  privacy,
}

/// Opens [url] in the browser inside the app; false when it could not.
typedef LegalPageOpener = Future<bool> Function(Uri url);

Future<bool> _inAppBrowser(Uri url) =>
    launchUrl(url, mode: LaunchMode.inAppBrowserView);

/// Opens [page] in the browser inside the app (spec 003, research R20).
/// Without an address in the build config, it opens the "Em breve" screen
/// of today. Answers false when the browser did not open, for the screen to
/// say so.
Future<bool> openLegalPage(
  BuildContext context,
  LegalPage page, {
  AccountConfig? config,
  LegalPageOpener open = _inAppBrowser,
}) async {
  final settings =
      config ??
      (getIt.isRegistered<AccountConfig>()
          ? getIt<AccountConfig>()
          : const AccountConfig());
  final url = switch (page) {
    LegalPage.terms => settings.termsUrl,
    LegalPage.privacy => settings.privacyUrl,
  };
  if (url == null) {
    unawaited(
      ProfileTopicRoute(
        topic: switch (page) {
          LegalPage.terms => ProfileTopic.terms,
          LegalPage.privacy => ProfileTopic.privacyPolicy,
        },
      ).push<void>(context),
    );
    return true;
  }
  try {
    return await open(url);
  } on Object {
    return false;
  }
}
