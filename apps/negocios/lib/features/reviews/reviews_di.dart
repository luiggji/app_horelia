import 'package:get_it/get_it.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/reviews/data/repositories/supabase_salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/data/services/demo_salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/data/services/salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/domain/use_cases/load_salon_context.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_context_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_reviews_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// What the reply sheet needs: the review and the reply it has now.
typedef ReplyArgs = ({String reviewId, String? current});

/// Registers the salon's reviews (NGW-05). [supabase] is null for the
/// demonstration, which answers as the same functions.
void registerReviewsFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<SalonReviewsService>(
      () => supabase == null
          ? DemoSalonReviewsService(clock: getIt<Clock>())
          : SupabaseSalonReviewsService(supabase),
    )
    ..registerLazySingleton<SalonReviewsRepository>(
      () => SupabaseSalonReviewsRepository(getIt()),
    )
    ..registerFactoryParam<SalonReviewsViewModel, String, void>(
      (establishmentId, _) =>
          SalonReviewsViewModel(getIt(), establishmentId: establishmentId),
    )
    ..registerFactory<LoadSalonContext>(
      () => LoadSalonContext(
        establishments: getIt(),
        reviews: getIt(),
        agenda: getIt(),
        clock: getIt<Clock>(),
      ),
    )
    ..registerFactoryParam<SalonContextViewModel, String, void>(
      (establishmentId, _) =>
          SalonContextViewModel(getIt(), establishmentId: establishmentId),
    )
    ..registerFactoryParam<ReplyViewModel, ReplyArgs, void>(
      (args, _) => ReplyViewModel(
        getIt(),
        reviewId: args.reviewId,
        current: args.current,
      ),
    )
    ..registerFactoryParam<ReportViewModel, String, void>(
      (reviewId, _) => ReportViewModel(getIt(), reviewId: reviewId),
    );
}
