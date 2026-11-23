import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/router/entry_flow.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Permissões (CLI-06): location first, then notifications, each explained
/// before the phone asks. "Agora não" goes on just the same.
class PermissionView extends StatelessWidget {
  const PermissionView({required this.kind, super.key});

  final PermissionKind kind;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<PermissionViewModel>(param1: kind),
    child: PermissionContent(kind: kind),
  );
}

class PermissionContent extends StatelessWidget {
  const PermissionContent({required this.kind, super.key});

  final PermissionKind kind;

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
        return Scaffold(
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
        );
      },
    );
  }
}
