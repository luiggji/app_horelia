import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_state.dart';
import 'package:horelia_cliente/features/splash/ui/view_models/splash_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Loads what the splash shows before it starts counting its time.
typedef SplashPreparation = Future<void> Function(BuildContext context);

/// The first screen (CLI-01): the brand while the app gets ready, then the
/// destination the splash decided.
class SplashView extends StatelessWidget {
  const SplashView({this.prepare = HSplash.precache, super.key});

  /// Loads the splash images; tests pass a function that does nothing.
  final SplashPreparation prepare;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<SplashViewModel>(),
    child: SplashContent(prepare: prepare),
  );
}

class SplashContent extends StatefulWidget {
  const SplashContent({required this.prepare, super.key});

  /// The longest wait for the images: on a slow connection the splash goes
  /// on without them rather than holding the app.
  static const Duration maxPreparation = Duration(seconds: 1);

  final SplashPreparation prepare;

  @override
  State<SplashContent> createState() => _SplashContentState();
}

class _SplashContentState extends State<SplashContent> {
  bool _prepared = false;
  Timer? _timeout;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_timeout != null || _prepared) return;
    // The splash time starts once the flower and the name are on screen, so
    // the whole brand shows for the full time (slow image loading on the web
    // preview cut it short). After maxPreparation it goes on without them.
    _timeout = Timer(SplashContent.maxPreparation, _start);
    unawaited(widget.prepare(context).whenComplete(_start));
  }

  void _start() {
    if (_prepared || !mounted) return;
    _prepared = true;
    _timeout?.cancel();
    unawaited(context.read<SplashViewModel>().start());
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SplashViewModel, SplashState>(
      listener: (context, state) {
        if (state case SplashSuccess(:final destination)) {
          switch (destination) {
            case StartDestination.welcome:
              const WelcomeRoute().go(context);
            case StartDestination.home:
              const HomeRoute().go(context);
          }
        }
      },
      builder: (context, state) => Scaffold(
        body: switch (state) {
          SplashFailure(:final failure) => _Failure(
            message: failureMessage(l10n, failure),
            actionLabel: l10n.tryAgain,
            onRetry: context.read<SplashViewModel>().start,
          ),
          _ => HSplash(
            tagline: l10n.brandTagline,
            semanticLabel: l10n.splashSemanticLabel,
            loadingLabel: l10n.loading,
          ),
        },
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({
    required this.message,
    required this.actionLabel,
    required this.onRetry,
  });

  final FailureMessage message;
  final String actionLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: SingleChildScrollView(
        child: HStateView(
          icon: message.icon,
          title: message.title,
          message: message.message,
          actionLabel: actionLabel,
          onAction: onRetry,
        ),
      ),
    ),
  );
}
