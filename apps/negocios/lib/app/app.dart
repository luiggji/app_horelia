import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/app/access/install_prompt.dart';
import 'package:horelia_negocios/app/access/panel_watch.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/flavor.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/account_view_model.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Horélia Negócios: theme, Brazilian Portuguese texts and routes.
class HoreliaNegociosApp extends StatefulWidget {
  const HoreliaNegociosApp({required this.flavor, this.router, super.key});

  final AppFlavor flavor;

  /// The router to use; tests pass their own.
  final GoRouter? router;

  @override
  State<HoreliaNegociosApp> createState() => _HoreliaNegociosAppState();
}

class _HoreliaNegociosAppState extends State<HoreliaNegociosApp> {
  late final GoRouter _router =
      widget.router ??
      createRouter(
        session: getIt<SessionListenable>(),
        gate: getIt.isRegistered<AccessGate>() ? getIt<AccessGate>() : null,
      );

  AccessWatch? _accessWatch;
  StreamSubscription<String>? _lost;

  @override
  void initState() {
    super.initState();
    // Spec 010 (T067): the checks of access and of the build, for every
    // screen of a salon, every five minutes and when the tab comes back.
    if (getIt.isRegistered<AccessGate>()) {
      final watch = AccessWatch(
        gate: getIt(),
        currentSalon: () =>
            salonIdOf(_router.routeInformationProvider.value.uri),
      )..start();
      _accessWatch = watch;
      _lost = watch.lost.listen((_) => _leaveLostSalon());
    }
    if (getIt.isRegistered<VersionWatch>()) getIt<VersionWatch>().start();
    if (getIt.isRegistered<InstallPrompt>()) getIt<InstallPrompt>().start();
    // A visible agenda of the salon already updates live: no second notice
    // for the same thing (push-sw.js asks, US-107).
    if (getIt.isRegistered<WebPushRepository>()) {
      getIt<WebPushRepository>().answerShowing(
        (establishmentId) => _router.routeInformationProvider.value.uri.path
            .startsWith('/e/$establishmentId/agenda'),
      );
    }
  }

  /// Her access went while the salon was open (FR-019): nothing of it stays
  /// on screen, and she picks another salon.
  void _leaveLostSalon() {
    // A form open on the salon cannot be saved any more: leave without
    // asking "Sair sem salvar?" (spec 009, US-096, scenario 4).
    UnsavedChangesGuard.releaseAll();
    _router.go(const EstablishmentsRoute(list: true).location);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _router.routerDelegate.navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      HToast.show(
        context,
        message: AppLocalizations.of(context).agendaAccessLost,
      );
    });
  }

  @override
  void dispose() {
    unawaited(_lost?.cancel());
    _accessWatch?.dispose();
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<AccountViewModel>(
    create: (_) => getIt<AccountViewModel>(),
    child: MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: HoreliaTheme.light(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => widget.flavor.showsEnvironment
          ? Banner(
              message: widget.flavor.name.toUpperCase(),
              location: BannerLocation.bottomStart,
              color: HoreliaColors.of(context).plum,
              child: child,
            )
          : child!,
    ),
  );
}
