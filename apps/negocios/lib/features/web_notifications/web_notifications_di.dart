import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_negocios/app/config.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/app/observability/panel_events.dart';
import 'package:horelia_negocios/features/web_notifications/data/repositories/browser_web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_service.dart';
import 'package:horelia_negocios/features/web_notifications/domain/repositories/web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/ui/view_models/web_notifications_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The notices of this browser exist: the public VAPID key is set
/// (FR-043; empty, the screen and the invitation hide).
bool webNoticesEnabled() =>
    GetIt.instance.isRegistered<WebPushRepository>() &&
    GetIt.instance<WebPushRepository>().available;

/// Registers the notices of this browser (spec 010, NGW-37). [supabase]
/// is null for the demonstration; a [WebPushBridge] registered before
/// (tests) stands in for the browser.
void registerWebNotificationsFeature(
  GetIt getIt, {
  SupabaseClient? supabase,
  Analytics analytics = const DisabledAnalytics(),
}) {
  WebPushBridge bridge() => getIt.isRegistered<WebPushBridge>()
      ? getIt<WebPushBridge>()
      : currentWebPushBridge();
  getIt
    ..registerLazySingleton<WebPushService>(
      () => supabase == null
          ? DemoWebPushService()
          : SupabaseWebPushService(supabase),
    )
    ..registerLazySingleton<WebPushRepository>(
      () => BrowserWebPushRepository(
        bridge: bridge(),
        service: getIt(),
        vapidPublicKey: getIt.isRegistered<NegociosConfig>()
            ? getIt<NegociosConfig>().webPushVapidPublicKey
            : null,
      ),
    )
    ..registerFactory<WebNotificationsViewModel>(
      () => WebNotificationsViewModel(
        getIt(),
        onEnabled: () => unawaited(
          analytics.track(
            PanelEvents.webPushEnabled,
            properties: {'platform': bridge().platform},
          ),
        ),
      ),
    );
}
