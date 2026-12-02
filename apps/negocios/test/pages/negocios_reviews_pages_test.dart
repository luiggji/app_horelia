import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/views/salon_reviews_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/page_golden.dart';
import '../helpers/test_app.dart';

class _MockReviews extends Mock implements SalonReviewsRepository;

/// The page goldens of NGW-05 (`V2-NGW-05-*`): the real screen with the
/// demonstration, on the "now" of the boards. Wide at 1440 × 900; the
/// professional on a phone at 390 × 844, with normal and twice the text.
void main() {
  setUpAll(() => registerFallbackValue(ReviewFilter.all));

  const owner = SalonReviewsView(establishmentId: DemoIds.belaFlor);
  const professional = SalonReviewsView(establishmentId: DemoIds.dalia);

  group('NGW-05', () {
    setUp(setUpApp);

    negociosPageGolden('ngw_05_reviews', wide: true, page: () => owner);
    negociosPageGolden(
      'ngw_05_reply',
      wide: true,
      page: () => owner,
      before: (tester) async {
        await tester.tap(find.text('Responder').first);
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextField),
          'Obrigada pelo retorno, Patrícia! Pedimos desculpas pela espera.',
        );
      },
    );
    negociosPageGolden(
      'ngw_05_report',
      wide: true,
      page: () => owner,
      before: (tester) async {
        await tester.tap(find.text('Pedir análise').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Outro motivo'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Enviar pedido'));
      },
    );
    negociosPageGolden(
      'ngw_05_delete',
      wide: true,
      page: () => owner,
      before: (tester) async {
        await tester.tap(find.text('Apagar resposta').first);
      },
    );
    negociosPageGolden(
      'ngw_05_unanswered',
      wide: true,
      page: () => owner,
      before: (tester) async {
        await tester.tap(find.text('Sem resposta').first);
      },
    );
    negociosPageGolden('ngw_05_professional_phone', page: () => professional);
  });

  for (final (name, answer) in [
    ('empty', 'empty'),
    ('unanswered_empty', 'unanswered'),
    ('offline', 'offline'),
    ('error', 'error'),
  ]) {
    group('NGW-05 $name', () {
      setUp(() async {
        await setUpApp();
        final repository = _MockReviews();
        when(() => repository.photo(any())).thenReturn(null);
        when(() => repository.publicStats(any()))
            .thenAnswer((_) async => const Failure(NotFoundFailure()));
        const summary = SalonReviewsSummary(
          count: 0,
          unanswered: 0,
          publicThreshold: 3,
        );
        when(
          () => repository.list(
            any(),
            filter: any(named: 'filter'),
            cursor: any(named: 'cursor'),
          ),
        ).thenAnswer((invocation) async {
          final filter =
              invocation.namedArguments[#filter] as ReviewFilter? ??
              ReviewFilter.all;
          return switch (answer) {
            'offline' => const Failure(NetworkFailure()),
            'error' => const Failure(ServerFailure()),
            'unanswered' when filter == ReviewFilter.all => const Success(
              SalonReviewsPage(
                role: MembershipRole.owner,
                canReply: true,
                summary: SalonReviewsSummary(
                  count: 2,
                  unanswered: 0,
                  publicThreshold: 3,
                ),
              ),
            ),
            _ => Success(
              SalonReviewsPage(
                role: MembershipRole.owner,
                canReply: true,
                summary: answer == 'unanswered'
                    ? summary.copyWith(count: 2)
                    : summary,
              ),
            ),
          };
        });
        getIt
          ..unregister<SalonReviewsRepository>()
          ..registerSingleton<SalonReviewsRepository>(repository);
      });

      negociosPageGolden(
        'ngw_05_state_$name',
        wide: true,
        page: () => owner,
        before: answer == 'unanswered'
            ? (tester) async {
                await tester.tap(find.text('Sem resposta').first);
              }
            : null,
      );
    });
  }
}
