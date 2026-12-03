import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/widgets/external_link_notice.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [url] in the app that handles it; false when it could not.
typedef ExternalOpener = Future<bool> Function(Uri url);

Future<bool> _externalApp(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

/// The links of a place that leave the app: its WhatsApp, its Instagram and
/// the way there (spec 004, contracts/app.md "Links do perfil"). Only a
/// real place opens them, and only with the real data on: a demonstration
/// place keeps the notice of spec 002.
class ExternalLinks {
  const ExternalLinks({
    required this.realData,
    this.demoSlugs = const {},
    this.open = _externalApp,
  });

  /// The switch of the build (`HORELIA_REAL_DATA`).
  final bool realData;

  /// The places of the demonstration, which never open a link.
  final Set<String> demoSlugs;

  /// How a link opens; the tests count what it was given.
  final ExternalOpener open;

  /// Whether the links of the place at `/places/<slug>` open.
  bool opensFor(String slug) => realData && !demoSlugs.contains(slug);

  /// The chat with [digits], the number with the country code.
  static Uri whatsapp(String digits) => Uri.https('wa.me', '/$digits');

  /// The profile of [handle], with or without the @.
  static Uri instagram(String handle) =>
      Uri.https('www.instagram.com', '/${handle.replaceFirst('@', '')}/');

  /// The point of the place on the map, which the phone opens in the map
  /// app it has (Google Maps on Android, the browser otherwise).
  static Uri directions({
    required double latitude,
    required double longitude,
  }) => Uri.https('www.google.com', '/maps/search/', {
    'api': '1',
    'query': '$latitude,$longitude',
  });
}

/// Opens [url], a link of the place at `/places/<slug>`, outside the app.
/// A demonstration place only says the shortcut does not open yet; when the
/// phone cannot open it, a quick notice says so (DS-06).
Future<void> openPlaceLink(
  BuildContext context, {
  required String slug,
  required Uri url,
}) async {
  final links = getIt.isRegistered<ExternalLinks>()
      ? getIt<ExternalLinks>()
      : const ExternalLinks(realData: false);
  if (!links.opensFor(slug)) {
    showExternalLinkNotice(context);
    return;
  }
  final message = AppLocalizations.of(context).externalLinkFailed;
  bool opened;
  try {
    opened = await links.open(url);
  } on Object {
    opened = false;
  }
  if (!opened && context.mounted) HToast.show(context, message: message);
}
