import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/splash/domain/entities/start_destination.dart';
import 'package:horelia_cliente/features/splash/presentation/cubit/splash_cubit.dart';
import 'package:horelia_cliente/features/splash/presentation/cubit/splash_state.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The first screen (CLI-01): the brand while the app gets ready, then the
/// destination the splash decided.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final cubit = getIt<SplashCubit>();
      unawaited(cubit.start());
      return cubit;
    },
    child: const SplashView(),
  );
}

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<SplashCubit, SplashState>(
      listener: (context, state) {
        if (state case SplashSuccess(:final destination)) {
          switch (destination) {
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
            onRetry: context.read<SplashCubit>().start,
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
