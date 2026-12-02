import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/appointments/domain/repositories/appointment_changes.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/demo_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/routed_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/supabase_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/data/services/supabase_review_images.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:horelia_cliente/features/reviews/ui/review_images.dart';
import 'package:horelia_data/horelia_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the reviews feature (spec 007): with the real agenda, the
/// reviews of the database and, for the demonstration places and
/// appointments, the ones in memory (T090); without it, all demonstration.
/// And the use case that sends a review. It reads the demonstration
/// appointments, registered before it.
void registerReviewsFeature(GetIt getIt) {
  getIt.registerLazySingleton<DemoReviewsRepository>(
    () => DemoReviewsRepository(
      getIt<DemoController>(),
      getIt<DemoAppointmentsRepository>(),
    ),
  );
  if (usesRealAgenda(getIt)) {
    getIt
      ..registerLazySingleton<SupabaseReviewsRepository>(() {
        final client = getIt<SupabaseClient>();
        return SupabaseReviewsRepository(
          service: ReviewsService.supabase(client),
          appointments: getIt<AppointmentChanges>(),
          mapper: ReviewMapper(
            catalogMediaUrl: client.storage
                .from(AgendaService.mediaBucket)
                .getPublicUrl,
            // The bucket is private: its files open through the
            // authenticated address, which its read policy decides.
            reviewMediaUrl: (path) =>
                SupabaseReviewImages.objectUrl(client.storage.url, path),
          ),
        );
      })
      ..registerLazySingleton<ReviewImages>(
        () => SupabaseReviewImages.supabase(
          getIt<SupabaseClient>(),
          publishableKey: _publishableKey(),
        ),
      )
      ..registerLazySingleton<ReviewsRepository>(
        () => RoutedReviewsRepository(
          real: getIt<SupabaseReviewsRepository>(),
          demo: getIt<DemoReviewsRepository>(),
        ),
      );
  } else {
    getIt
      ..registerLazySingleton<ReviewImages>(() => ReviewImages.plain)
      ..registerLazySingleton<ReviewsRepository>(
        () => getIt<DemoReviewsRepository>(),
      );
  }
  getIt.registerLazySingleton<SubmitReview>(
    () => SubmitReview(getIt<ReviewsRepository>()),
  );
}

/// The publishable key of the build, checked and trimmed as
/// `SupabaseConfig` reads it; empty when the build has none (the photos
/// then go without headers).
String _publishableKey() {
  const given = String.fromEnvironment(SupabaseConfig.publishableKeyKey);
  // With a key, the bootstrap already opened Supabase with this config.
  return given.trim().isEmpty
      ? ''
      : SupabaseConfig.fromEnvironment().publishableKey;
}
