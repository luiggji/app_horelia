import 'package:get_it/get_it.dart';
import 'package:horelia_negocios/features/booking_rules/data/repositories/supabase_booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/booking_rules_service.dart';
import 'package:horelia_negocios/features/booking_rules/data/services/demo_booking_rules_service.dart';
import 'package:horelia_negocios/features/booking_rules/domain/repositories/booking_rules_repository.dart';
import 'package:horelia_negocios/features/booking_rules/ui/view_models/booking_rules_view_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Registers the booking rules of the salon (NGW-13). [supabase] is null
/// for the demonstration, which answers as the same functions.
void registerBookingRulesFeature(GetIt getIt, {SupabaseClient? supabase}) {
  getIt
    ..registerLazySingleton<BookingRulesService>(
      () => supabase == null
          ? DemoBookingRulesService()
          : SupabaseBookingRulesService(supabase),
    )
    ..registerLazySingleton<BookingRulesRepository>(
      () => SupabaseBookingRulesRepository(getIt()),
    )
    ..registerFactoryParam<BookingRulesViewModel, String, void>(
      (establishmentId, _) => BookingRulesViewModel(
        getIt(),
        getIt(),
        establishmentId: establishmentId,
      ),
    );
}
