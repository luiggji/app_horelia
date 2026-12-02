import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/features/appointments/appointments_di.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/booking/data/services/agenda_service.dart';
import 'package:horelia_cliente/features/reviews/data/mappers/review_mapper.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/demo_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/routed_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/supabase_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/services/reviews_service.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the reviews feature (spec 007): with the real agenda, the
/// reviews of the database and, for the demonstration places and
/// appointments, the ones in memory (T090); without it, all demonstration.
/// It reads the demonstration appointments, registered before it.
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
          mapper: ReviewMapper(
            catalogMediaUrl: client.storage
                .from(AgendaService.mediaBucket)
                .getPublicUrl,
            // The bucket is private: its files open through the
            // authenticated address, which its read policy decides.
            reviewMediaUrl: (path) =>
                '${client.storage.url}/object/authenticated/'
                '${ReviewsService.bucket}/$path',
          ),
        );
      })
      ..registerLazySingleton<ReviewsRepository>(
        () => RoutedReviewsRepository(
          real: getIt<SupabaseReviewsRepository>(),
          demo: getIt<DemoReviewsRepository>(),
        ),
      );
  } else {
    getIt.registerLazySingleton<ReviewsRepository>(
      () => getIt<DemoReviewsRepository>(),
    );
  }
}
