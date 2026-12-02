// The demonstration keeps working for the reviews (spec 007, T090): the
// fictitious places show their reviews, the demonstration visits can be
// reviewed and deleted in memory, and nothing of it calls the database.
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/features.dart';
import 'package:horelia_cliente/app/flavor.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/data/repositories/demo_appointments_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/demo_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/routed_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/data/repositories/supabase_reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_context.dart';
import 'package:horelia_cliente/features/reviews/domain/entities/review_draft.dart';
import 'package:horelia_cliente/features/reviews/domain/repositories/reviews_repository.dart';
import 'package:horelia_cliente/features/reviews/domain/use_cases/submit_review.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../helpers/catalog_fixtures.dart';
import '../helpers/fake_account.dart';
import '../helpers/fake_supabase.dart';

void main() {
  GetIt configure({required bool realData, SupabaseClient? supabase}) {
    final container = GetIt.asNewInstance();
    addTearDown(container.reset);
    configureDependencies(
      registerAccount: registerFakeAccount,
      flavor: AppFlavor.dev,
      features: AppFeatures(realData: realData),
      supabase: supabase,
      catalog: FakeCatalogRpc().source,
      container: container,
    );
    return container;
  }

  test('without the real data, the reviews are all demonstration', () {
    final container = configure(realData: false);

    expect(
      container<ReviewsRepository>(),
      same(container<DemoReviewsRepository>()),
    );
    expect(container.isRegistered<SupabaseReviewsRepository>(), isFalse);
    expect(container.isRegistered<SubmitReview>(), isTrue);
  });

  test(
    'with the real data, the demonstration never reaches the database',
    () async {
      final server = FakeSupabase();
      final container = configure(realData: true, supabase: server.client);
      container<DemoController>().session.value = DemoSession.signedIn;
      final reviews = container<ReviewsRepository>();
      expect(reviews, isA<RoutedReviewsRepository>());

      // The reviews of every fictitious place.
      for (final place in [
        DemoPlaces.studioBelaFlor,
        DemoPlaces.espacoDalia,
        DemoPlaces.atelieIris,
      ]) {
        final page = (await reviews.placeReviews(place.id)).valueOrNull!;
        expect(page.reviews, isNotEmpty, reason: place.name);
        expect(page.summary!.average, place.rating);
      }

      // A visit of the demonstration: reviewed, then deleted, in memory.
      const visit = DemoAppointments.pastManicureId;
      final context = (await reviews.context(visit)).valueOrNull!;
      expect(context.state, ReviewContextState.canReview);
      final outcome = await container<SubmitReview>()(
        const ReviewDraft(appointmentId: visit, requestId: 'q1', rating: 5),
      );
      final review = outcome.result.valueOrNull!;
      final rated = await container<DemoAppointmentsRepository>().get(visit);
      expect(rated.valueOrNull!.rating, 5);
      expect(rated.valueOrNull!.canReview, isFalse);
      expect((await reviews.delete(review.id)).isSuccess, isTrue);
      expect(
        (await reviews.context(visit)).valueOrNull!.state,
        ReviewContextState.canReview,
      );

      expect(server.requests, isEmpty);
    },
  );
}
