import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The app's texts in Brazilian Portuguese, for tests that need them outside
/// a widget.
final AppLocalizations l10n = lookupAppLocalizations(const Locale('pt'));

extension PumpApp on WidgetTester {
  /// Pumps [widget] with the app's theme and texts, and with reduced motion
  /// so endless animations (loaders, splash) do not keep the test busy.
  Future<void> pumpApp(Widget widget) => pumpWidget(
    MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        theme: HoreliaTheme.light(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: widget,
      ),
    ),
  );
}

/// The delegates of the app's texts, for tests that build their own
/// `MaterialApp`.
const List<LocalizationsDelegate<Object?>> appLocalizationsDelegates =
    AppLocalizations.localizationsDelegates;
