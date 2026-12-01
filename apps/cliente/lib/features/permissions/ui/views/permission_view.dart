import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/features/push/domain/entities/notification_offer.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Permissões (CLI-06): location first, then notifications, each explained
/// before the phone asks. "Agora não" goes on just the same.
class PermissionView extends StatelessWidget {
  const PermissionView({
    required this.kind,
    this.moment = OfferMoment.signUp,
    super.key,
  });

  final PermissionKind kind;

  /// Where the offer of notifications comes from (spec 006).
  final OfferMoment moment;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) {
      final viewModel = getIt<PermissionViewModel>(
        param1: kind,
        param2: moment,
      );
      // The notifications show only when they should (FR-013).
      unawaited(viewModel.check(entryHasCaller: entryHasCaller(context)));
      return viewModel;
    },
    child: PermissionContent(kind: kind, moment: moment),
  );
}

class PermissionContent extends StatelessWidget {
  const PermissionContent({
    required this.kind,
    this.moment = OfferMoment.signUp,
    super.key,
  });

  final PermissionKind kind;
  final OfferMoment moment;

  void _next(BuildContext context) => switch (kind) {
    PermissionKind.location => goToEntryStep(
      context,
      const PermissionRoute(kind: PermissionKind.notifications).location,
    ),
    PermissionKind.notifications => goAfterEntry(context),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final bottomInset = HoreliaSpacing.bottomAction(context);
    final (title, body, allow) = switch (kind) {
      PermissionKind.location => (
        l10n.locationTitle,
        l10n.locationBody,
        l10n.locationAllow,
      ),
      PermissionKind.notifications => (
        l10n.notificationsTitle,
        l10n.notificationsBody,
        l10n.notificationsAllow,
      ),
    };
    return BlocConsumer<PermissionViewModel, PermissionState>(
      listener: (context, state) {
        if (state is PermissionSuccess) _next(context);
      },
      builder: (context, state) {
        final viewModel = context.read<PermissionViewModel>();
        final loading = state is PermissionLoading;
        // Finding out whether to offer, or moving on: only the background.
        if (state is PermissionChecking || state is PermissionSuccess) {
          return Scaffold(backgroundColor: colors.offWhite);
        }
        // While the phone asks, the screen stays (flow rule 13, FR-017).
        return PopScope(
          canPop: !loading,
          child: Scaffold(
            backgroundColor: colors.offWhite,
            body: SafeArea(
              bottom: false,
              child: CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        HoreliaSpacing.readingMargin,
                        HoreliaSpacing.s24,
                        HoreliaSpacing.readingMargin,
                        bottomInset,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          switch (kind) {
                            PermissionKind.location => HLocationIllustration(
                              placeName: l10n.locationSamplePlace,
                              placeDetail: l10n.locationSampleDetail,
                              distance: l10n.locationSampleDistance,
                              semanticLabel: l10n.locationIllustration,
                            ),
                            PermissionKind.notifications =>
                              HNotificationsIllustration(
                                appName: l10n.appTitle,
                                front: HNotificationSample(
                                  title: l10n.notificationsSampleReminderTitle,
                                  body: l10n.notificationsSampleReminderBody,
                                  time: l10n.notificationsSampleReminderTime,
                                ),
                                back: HNotificationSample(
                                  title: l10n.notificationsSampleSlotTitle,
                                  body: l10n.notificationsSampleSlotBody,
                                  time: l10n.notificationsSampleSlotTime,
                                ),
                                semanticLabel: l10n.notificationsIllustration,
                              ),
                          },
                          const SizedBox(height: HoreliaSpacing.s24),
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: HoreliaTextStyles.titleLg.copyWith(
                                color: colors.plum,
                              ),
                            ),
                          ),
                          const SizedBox(height: HoreliaSpacing.s10),
                          Text(
                            body,
                            style: HoreliaTextStyles.bodyLg.copyWith(
                              color: colors.ink,
                            ),
                          ),
                          const SizedBox(height: HoreliaSpacing.s8),
                          const Spacer(),
                          // The steps of the sign-up; right after signing in
                          // it is the only screen.
                          if (moment == OfferMoment.signUp) ...[
                            Center(
                              child: HStepDots(
                                count: PermissionKind.values.length,
                                current: kind.index,
                                semanticLabel: l10n.permissionStep(
                                  kind.index + 1,
                                  PermissionKind.values.length,
                                ),
                              ),
                            ),
                            const SizedBox(height: HoreliaSpacing.s16),
                          ],
                          HButton.primary(
                            label: allow,
                            loading: loading,
                            onPressed: loading
                                ? null
                                : () => unawaited(viewModel.allow()),
                          ),
                          HButton.text(
                            label: l10n.notNow,
                            onPressed: loading ? null : viewModel.skip,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
