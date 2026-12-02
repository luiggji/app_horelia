import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/reviews/data/repositories/supabase_salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/data/services/demo_salon_reviews_service.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';

void main() {
  late SupabaseSalonReviewsRepository repository;

  setUp(() {
    repository = SupabaseSalonReviewsRepository(
      DemoSalonReviewsService(
        clock: FixedClock(DateTime.utc(2026, 11, 27, 17)),
      ),
    );
  });

  Future<SalonReviewsPage> list(
    String id, [
    ReviewFilter filter = ReviewFilter.all,
  ]) async => (await repository.list(id, filter: filter)).valueOrNull!;

  test(
    'the owner of the Bela Flor replies; the professional does not',
    () async {
      final owner = await list(DemoIds.belaFlor);
      expect(owner.role, MembershipRole.owner);
      expect(owner.canReply, isTrue);
      expect(owner.reviews.any((r) => r.report != null), isTrue);
      final professional = await list(DemoIds.dalia);
      expect(professional.canReply, isFalse);
      expect(professional.reviews.every((r) => r.report == null), isTrue);
    },
  );

  test('the Primavera has no reviews and the clients see no rating', () async {
    final page = await list(DemoIds.primavera);
    expect(page.reviews, isEmpty);
    expect(page.summary.belowThreshold, isTrue);
  });

  test('another salon is forbidden', () async {
    final result = await repository.list('outro');
    expect(result.failureOrNull, isA<PermissionFailure>());
  });

  test('the unanswered filter brings only the ones waiting', () async {
    final page = await list(DemoIds.belaFlor, ReviewFilter.unanswered);
    expect(page.reviews, isNotEmpty);
    expect(page.reviews.every((r) => r.unanswered), isTrue);
    expect(page.summary.unanswered, page.reviews.length);
  });

  test('reply, edit and delete, with the refusals of the server', () async {
    final first = (await list(DemoIds.belaFlor)).reviews.first;
    final saved = await repository.saveReply(first.id, ' Obrigada! ');
    expect(saved.valueOrNull?.reply?.body, 'Obrigada!');
    expect(saved.valueOrNull?.reply?.edited, isFalse);
    final edited = await repository.saveReply(first.id, 'Obrigada, Patrícia!');
    expect(edited.valueOrNull?.reply?.edited, isTrue);
    final same = await repository.saveReply(first.id, 'Obrigada, Patrícia!');
    expect(same.valueOrNull?.reply, edited.valueOrNull?.reply);
    expect(
      (await repository.saveReply(first.id, '   ')).failureOrNull,
      const ConflictFailure(code: SalonReviewCodes.invalidRequest),
    );
    final deleted = await repository.deleteReply(first.id);
    expect(deleted.valueOrNull?.reply, isNull);
    expect(
      (await repository.saveReply('nada', 'x')).failureOrNull,
      isA<NotFoundFailure>(),
    );
    final down = (await list(DemoIds.belaFlor)).reviews
        .firstWhere((r) => !r.isPublished);
    expect(
      (await repository.saveReply(down.id, 'x')).failureOrNull,
      const ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
    );
  });

  test('a request: "Outro" needs the note, an open one comes back, a kept '
      'one is refused', () async {
    final reviews = (await list(DemoIds.belaFlor)).reviews;
    final fresh = reviews.first;
    expect(
      (await repository.requestAnalysis(
        fresh.id,
        ReviewReportReason.other,
        note: 'curta',
      )).failureOrNull,
      const ConflictFailure(code: SalonReviewCodes.invalidRequest),
    );
    final created = await repository.requestAnalysis(
      fresh.id,
      ReviewReportReason.offensive,
    );
    expect(created.valueOrNull?.status, ReviewReportStatus.open);
    final again = await repository.requestAnalysis(
      fresh.id,
      ReviewReportReason.advertising,
    );
    expect(again.valueOrNull?.id, created.valueOrNull?.id);
    final kept = reviews.firstWhere(
      (r) => r.report?.status == ReviewReportStatus.dismissed,
    );
    expect(
      (await repository.requestAnalysis(
        kept.id,
        ReviewReportReason.offensive,
      )).failureOrNull,
      const ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided),
    );
    final down = reviews.firstWhere((r) => !r.isPublished);
    expect(
      (await repository.requestAnalysis(
        down.id,
        ReviewReportReason.offensive,
      )).failureOrNull,
      const ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
    );
  });

  test(
    'the public numbers of the open salons; the closed one has none',
    () async {
      final stats = (await repository.publicStats(DemoIds.belaFlor))
          .valueOrNull;
      expect(stats?.starCounts, hasLength(5));
      expect(stats?.topHighlights, isNotEmpty);
      expect(stats?.zone?.name, 'America/Sao_Paulo');
      expect(
        (await repository.publicStats(DemoIds.primavera)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    },
  );

  test('the demonstration has no photo files', () {
    expect(repository.photo('demo.jpg'), isNull);
  });
}
