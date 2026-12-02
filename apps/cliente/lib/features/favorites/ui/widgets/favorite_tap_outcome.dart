import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the screen does after a tap on a heart ended as [outcome]: the
/// entry flow for a guest (or the sign-up still to finish), then [resume]
/// once she is back on this screen (flow rule 16); the notice of DS-06 when
/// it could not be saved (FR-003).
Future<void> showFavoriteTapOutcome(
  BuildContext context,
  FavoriteTap outcome, {
  required Future<FavoriteTap> Function() resume,
}) async {
  switch (outcome) {
    case FavoriteTap.needsSignIn || FavoriteTap.needsProfile:
      // The entry flow ends back on this screen, with nothing of it left in
      // between (`entry_flow.dart`).
      await (outcome == FavoriteTap.needsSignIn
          ? const SignInRoute().push<void>(context)
          : const SignUpRoute().push<void>(context));
      if (!context.mounted) return;
      final resumed = await resume();
      if (!context.mounted) return;
      // Back again without an account: nothing more to ask now.
      if (resumed == FavoriteTap.needsSignIn ||
          resumed == FavoriteTap.needsProfile) {
        return;
      }
      await showFavoriteTapOutcome(context, resumed, resume: resume);
    case FavoriteTap.limitReached:
      HToast.show(
        context,
        message: AppLocalizations.of(context).favoritesLimitReached,
      );
    case FavoriteTap.failed:
      HToast.show(
        context,
        message: AppLocalizations.of(context).favoriteSaveFailed,
      );
    case FavoriteTap.done || FavoriteTap.ignored:
      break;
  }
}
