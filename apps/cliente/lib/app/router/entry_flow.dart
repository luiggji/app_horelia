import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';

/// How the entry flow (the entry screen, its e-mail step, the code, the
/// sign-up and the permissions) moves on and ends, for whoever opened it.
///
/// Opened from the first opening of the app, it ends on Início, after the
/// permission screens for a new account. Opened over another screen,
/// because a guest tapped something that asks for an account (a heart,
/// Agendamentos, the review of a booking), it ends back on that screen,
/// kept as she left it under the flow, with no permission screens and no
/// step of the flow left in between.

/// The paths of the routes of the entry flow, as go_router names their
/// pages.
const Set<String> _entryPaths = {
  '/',
  '/sign-in',
  'email',
  'code',
  '/sign-up',
  '/permissions/:kind',
};

bool _isEntry(RouteMatchBase match) {
  final route = match.route;
  return route is GoRoute && _entryPaths.contains(route.path);
}

/// Whether the entry flow on screen was opened over another screen, which
/// is still under it. Never outside a router (a screen shown on its own).
bool entryHasCaller(BuildContext context) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return false;
  final matches = router.routerDelegate.currentConfiguration.matches;
  if (matches.isEmpty || !_isEntry(matches.last)) return false;
  return matches.any((match) => !_isEntry(match));
}

/// Goes to the next step of the entry flow, at [location] (the `location` of
/// a typed route): in place of the current step, so the screen that opened
/// the flow stays under it.
void goToEntryStep(BuildContext context, String location) =>
    entryHasCaller(context)
    ? context.pushReplacement(location)
    : context.go(location);

/// Ends the entry flow of an account that already exists: with nothing under
/// the flow, through the offer of notifications, which shows only when it
/// should (spec 006, P1); over another screen, straight back to it.
void goAfterSignIn(BuildContext context) => entryHasCaller(context)
    ? goAfterEntry(context)
    : goToEntryStep(
        context,
        const PermissionRoute(
          kind: PermissionKind.notifications,
          moment: OfferMoment.signIn,
        ).location,
      );

/// Ends the entry flow: back to the screen that opened it, Início when the
/// app itself did.
void goAfterEntry(BuildContext context) {
  if (entryHasCaller(context)) {
    Navigator.of(
      context,
      rootNavigator: true,
    ).popUntil((route) => !_entryPaths.contains(route.settings.name));
  } else {
    const HomeRoute().go(context);
  }
}
