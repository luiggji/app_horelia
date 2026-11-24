import 'dart:async';

import 'package:flutter/foundation.dart';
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

/// Loads the images of the splash while the system splash stays on screen:
/// Flutter holds its first frame until they are ready (or until
/// [SplashContent.maxPreparation]), so the flower is there when the entrance
/// starts and never pops in halfway through it.
Future<void> prepareSplash(BuildContext context) async {
  final binding = WidgetsBinding.instance..deferFirstFrame();
  try {
    await HSplash.precache(context).timeout(SplashContent.maxPreparation);
  } on TimeoutException {
    // The splash goes on without the images.
  } finally {
    binding.allowFirstFrame();
  }
}

/// The first screen (CLI-01): the brand while the app gets ready, then the
/// destination the splash decided.
///
/// It takes over from the system splash, which shows only the off-white
/// background: its first frame is that same background, and from it the
/// whole entrance plays (the flower opens, the hand turns, the name, the
/// phrase and the bar appear). When the app is ready, the first screen fades
/// in over it.
class SplashView extends StatelessWidget {
  const SplashView({this.prepare = prepareSplash, super.key});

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
  bool _failed = false;
  Timer? _timeout;

  /// The web page draws the splash before Flutter starts, already open.
  /// On the phone it plays its entrance from the plain system splash, once
  /// the images are ready; after a failure it comes back whole, without
  /// opening again.
  HSplashEntrance get _entrance {
    if (kIsWeb || _failed) return HSplashEntrance.open;
    return _prepared ? HSplashEntrance.opening : HSplashEntrance.waiting;
  }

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
    setState(() => _prepared = true);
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
        if (state is SplashFailure) _failed = true;
        if (state case SplashSuccess(:final destination)) {
          switch (destination) {
            case StartDestination.entry:
              const SignInRoute().go(context);
            case StartDestination.signUp:
              const SignUpRoute().go(context);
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
            entrance: _entrance,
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
