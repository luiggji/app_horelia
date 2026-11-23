import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';

/// Registers the notifications feature: the demonstration repository until
/// the notifications spec brings the real one, and a new ViewModel for each
/// screen.
void registerNotificationsFeature(GetIt getIt) {
  getIt
    ..registerLazySingleton<NotificationsRepository>(
      () => DemoNotificationsRepository(getIt<DemoController>()),
      dispose: (repository) {
        if (repository is DemoNotificationsRepository) {
          unawaited(repository.dispose());
        }
      },
    )
    ..registerFactory<NotificationsViewModel>(
      () => NotificationsViewModel(getIt()),
    )
    ..registerFactory<NotificationPreferencesViewModel>(
      () => NotificationPreferencesViewModel(getIt()),
    );
}
