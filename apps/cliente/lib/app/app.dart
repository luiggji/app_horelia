import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/demo/demo_panel.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/shell/session_notice_host.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The Horélia app for clients: theme, Brazilian Portuguese texts and routes.
class HoreliaClienteApp extends StatefulWidget {
  const HoreliaClienteApp({required this.flavor, this.router, super.key});

  final AppFlavor flavor;

  /// The router to use; tests pass their own. Defaults to [createRouter].
  final GoRouter? router;

  @override
  State<HoreliaClienteApp> createState() => _HoreliaClienteAppState();
}

class _HoreliaClienteAppState extends State<HoreliaClienteApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final GoRouter _router =
      widget.router ?? createRouter(navigatorKey: _navigatorKey);

  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
    theme: HoreliaTheme.light(),
    locale: const Locale('pt', 'BR'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    routerConfig: _router,
    debugShowCheckedModeBanner: false,
    builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
      // Transparent system bars with dark icons on the light screens of the
      // MVP, drawn edge to edge (`SystemUiOverlayStyle.dark` would paint the
      // Android navigation bar black under the app).
      value: HoreliaSystemUi.light,
      child: _EnvironmentBanner(
        flavor: widget.flavor,
        // The notice of a session the server ended shows over any screen.
        child: SessionNoticeHost(
          child: widget.flavor.showsEnvironment && widget.router == null
              ? DemoPanelHost(
                  controller: getIt<DemoController>(),
                  navigatorKey: _navigatorKey,
                  onRestart: () => _router.go(const SplashRoute().location),
                  child: child!,
                )
              : child!,
        ),
      ),
    ),
  );
}

/// Marks dev and stg builds with the environment name in a corner.
class _EnvironmentBanner extends StatelessWidget {
  const _EnvironmentBanner({required this.flavor, required this.child});

  final AppFlavor flavor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!flavor.showsEnvironment) return child;
    return Banner(
      message: flavor.name.toUpperCase(),
      location: BannerLocation.topEnd,
      color: HoreliaColors.of(context).plum,
      child: child,
    );
  }
}
