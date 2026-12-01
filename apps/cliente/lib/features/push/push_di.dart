import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/push/data/repositories/demo_notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/demo_push_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/disabled_push_repository.dart';
import 'package:horelia_cliente/features/push/data/repositories/local_notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/notification_offer_repository.dart';
import 'package:horelia_cliente/features/push/domain/repositories/push_repository.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/answer_notification_offer.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/get_active_channels.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/should_offer_notifications.dart';
import 'package:horelia_cliente/features/push/domain/use_cases/sign_out_and_forget_device.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the push feature (spec 006).
///
/// With the real data there is no push until the push service is wired in
/// the bootstrap (T044): the app runs as before (FR-011). The
/// demonstration has a phone that never asked, so the offer of CLI-06 and
/// CLI-35 can be seen.
void registerPushFeature(GetIt getIt) {
  if (usesRealAgenda(getIt)) {
    getIt
      ..registerLazySingleton<PushRepository>(DisabledPushRepository.new)
      ..registerLazySingleton<NotificationOfferRepository>(
        () => LocalNotificationOfferRepository(
          accountId: () => getIt<SupabaseClient>().auth.currentUser?.id,
        ),
      );
  } else {
    getIt
      ..registerLazySingleton<PushRepository>(
        () => DemoPushRepository(getIt<DemoController>()),
      )
      ..registerLazySingleton<NotificationOfferRepository>(
        () => DemoNotificationOfferRepository(getIt<DemoController>()),
      );
  }
  getIt
    ..registerLazySingleton<GetActiveChannels>(
      () => GetActiveChannels(getIt(), getIt()),
    )
    ..registerLazySingleton<ShouldOfferNotifications>(
      () => ShouldOfferNotifications(getIt(), getIt(), getIt()),
    )
    ..registerLazySingleton<AnswerNotificationOffer>(
      () => AnswerNotificationOffer(getIt(), getIt()),
    )
    ..registerLazySingleton<SignOutAndForgetDevice>(
      () => SignOutAndForgetDevice(getIt(), getIt()),
    );
}
