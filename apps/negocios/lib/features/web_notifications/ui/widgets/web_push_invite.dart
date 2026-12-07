import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/web/browser.dart';
import 'package:horelia_negocios/app/widgets/panel_banners.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_state.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_view_model.dart';
import 'package:horelia_negocios/features/web_notifications/web_notifications_di.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The invitation to turn the notices on (NGW-37), on the agenda, before
/// the browser asks: "Ligar" and "Agora não", once on this device.
/// Otherwise [orElse].
class WebPushInvite extends StatefulWidget {
  const WebPushInvite({required this.orElse, super.key});

  /// "Agora não" was answered on this device.
  static const String answeredKey = 'horelia.notices-answered';

  final Widget orElse;

  @override
  State<WebPushInvite> createState() => _WebPushInviteState();
}

class _WebPushInviteState extends State<WebPushInvite> {
  WebNotificationsViewModel? _viewModel;

  Browser? get _browser =>
      getIt.isRegistered<Browser>() ? getIt<Browser>() : null;

  bool get _answered => _browser?.readDevice(WebPushInvite.answeredKey) != null;

  @override
  void initState() {
    super.initState();
    if (webNoticesEnabled() && !_answered) {
      _viewModel = getIt<WebNotificationsViewModel>();
      unawaited(_viewModel!.load());
    }
  }

  @override
  void dispose() {
    unawaited(_viewModel?.close());
    super.dispose();
  }

  void _notNow() {
    _browser?.writeDevice(WebPushInvite.answeredKey, '1');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;
    final path =
        GoRouter.maybeOf(context)?.routeInformationProvider.value.uri.path ??
        '';
    if (viewModel == null || _answered || !path.endsWith('/agenda')) {
      return widget.orElse;
    }
    return BlocBuilder<WebNotificationsViewModel, WebNotificationsState>(
      bloc: viewModel,
      builder: (context, state) {
        final (show, busy, failed) = switch (state) {
          WebNotificationsReady(:final status, :final busy, :final failure) => (
            status == WebPushStatus.notAsked,
            busy,
            failure != null,
          ),
          WebNotificationsLoading() => (false, false, false),
        };
        if (!show) return widget.orElse;
        final l10n = AppLocalizations.of(context);
        return PanelBanner(
          icon: HoreliaIcons.notification,
          tone: PanelBannerTone.info,
          lead: l10n.noticesInviteTitle,
          message: failed
              ? '${l10n.noticesFailedTitle} ${l10n.noticesFailedMessage}'
              : l10n.noticesInviteMessage,
          actionLabel: failed ? l10n.noticesRetry : l10n.noticesTurnOn,
          primaryAction: true,
          onAction: busy ? null : () => unawaited(viewModel.enable()),
          dismissLabel: l10n.noticesNotNow,
          onDismiss: busy ? null : _notNow,
        );
      },
    );
  }
}
