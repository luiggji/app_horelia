import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/services/foreground_signals.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/demo_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/repositories/supabase_notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/data/services/notifications_service.dart';
import 'package:horelia_cliente/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notification_preferences_view_model.dart';
import 'package:horelia_cliente/features/notifications/ui/view_models/notifications_view_model.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the notifications feature: the real repository on the
/// database or the demonstration one, by `usesRealAgenda` (spec 005), and a
/// new ViewModel for each screen.
void registerNotificationsFeature(GetIt getIt) {
  if (usesRealAgenda(getIt)) {
    registerAgendaBackend(getIt);
    getIt.registerLazySingleton<NotificationsRepository>(
      () => SupabaseNotificationsRepository(
        NotificationsService.supabase(getIt<SupabaseClient>()),
        signals: getIt<HoreliaRealtime>().watch,
        resumes: appResumes,
        accountChanges: () => getIt<SupabaseClient>().auth.onAuthStateChange,
      ),
      dispose: (repository) {
        if (repository is SupabaseNotificationsRepository) {
          unawaited(repository.dispose());
        }
      },
    );
  } else {
    getIt.registerLazySingleton<NotificationsRepository>(
      () => DemoNotificationsRepository(getIt<DemoController>()),
      dispose: (repository) {
        if (repository is DemoNotificationsRepository) {
          unawaited(repository.dispose());
        }
      },
    );
  }
  getIt
    ..registerFactory<NotificationsViewModel>(
      () => NotificationsViewModel(getIt()),
    )
    ..registerFactory<NotificationPreferencesViewModel>(
      () => NotificationPreferencesViewModel(
        getIt(),
        getIt(),
        resumes: appResumes,
        analytics: getIt(),
      ),
    );
}
