import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/place_review_stats.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_context.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/domain/use_cases/load_salon_context.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_context_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

class _MockReviews extends Mock implements SalonReviewsRepository;

class _MockAgenda extends Mock implements SalonAgendaRepository;

class _MockAgendaData extends Mock implements SalonAgenda;

const salonId = '7b1e0c62-4f0a-4c39-9a51-0000000000e1';

void main() {
  late _MockEstablishments establishments;
  late _MockReviews reviews;
  late _MockAgenda agenda;
  final manaus = EstablishmentTimeZone.parse('America/Manaus').valueOrNull!;
  final cuiaba = EstablishmentTimeZone.parse('America/Cuiaba').valueOrNull!;
  const salon = MyEstablishment(
    id: salonId,
    name: 'Studio Bela Flor',
    status: EstablishmentStatus.approved,
    role: MembershipRole.owner,
    accentColor: 0xFF5B7F68,
  );
  final stats = PlaceReviewStats(
    starCounts: const [3, 2, 0, 0, 0],
    topHighlights: const [
      HighlightCount(highlight: ReviewHighlight.punctuality, count: 3),
    ],
    zone: manaus,
  );

  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  setUp(() {
    establishments = _MockEstablishments();
    reviews = _MockReviews();
    agenda = _MockAgenda();
    when(establishments.list).thenAnswer(
      (_) async => const Success(MyEstablishments(establishments: [salon])),
    );
  });

  LoadSalonContext build() => LoadSalonContext(
    establishments: establishments,
    reviews: reviews,
    agenda: agenda,
    clock: FixedClock(DateTime.utc(2026, 11, 27, 17)),
  );

  void agendaAnswers(Result<SalonAgenda> result) => when(
    () => agenda.agenda(
      establishmentId: any(named: 'establishmentId'),
      from: any(named: 'from'),
      view: any(named: 'view'),
      staffMemberId: any(named: 'staffMemberId'),
    ),
  ).thenAnswer((_) async => result);

  test(
    'the salon, the public numbers and the zone of the public read',
    () async {
      when(() => reviews.publicStats(salonId))
          .thenAnswer((_) async => Success(stats));
      final context = await build()(salonId);
      expect(context, SalonContext(zone: manaus, salon: salon, stats: stats));
      verifyNever(
        () => agenda.agenda(
          establishmentId: any(named: 'establishmentId'),
          from: any(named: 'from'),
          view: any(named: 'view'),
        ),
      );
    },
  );

  test('without a public place the zone comes from the agenda', () async {
    when(() => reviews.publicStats(salonId))
        .thenAnswer((_) async => const Failure(NotFoundFailure()));
    final data = _MockAgendaData();
    when(() => data.establishment).thenReturn(
      AgendaEstablishment(
        id: salonId,
        name: 'Studio Bela Flor',
        zone: cuiaba,
        status: EstablishmentStatus.closed,
      ),
    );
    agendaAnswers(Success(data));
    final context = await build()(salonId);
    expect(context.zone, cuiaba);
    expect(context.stats, isNull);
    expect(context.salon, salon);
  });

  test('with no source at all, São Paulo time and nothing else', () async {
    when(() => reviews.publicStats(salonId))
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    when(establishments.list)
        .thenAnswer((_) async => const Failure(NetworkFailure()));
    agendaAnswers(const Failure(NetworkFailure()));
    final context = await build()(salonId);
    expect(context, SalonContext(zone: fallbackSalonZone));
  });

  test('a public read without a known zone asks the agenda', () async {
    when(() => reviews.publicStats(salonId))
        .thenAnswer((_) async => const Success(PlaceReviewStats()));
    agendaAnswers(const Failure(PermissionFailure()));
    final context = await build()(salonId);
    expect(context.zone, fallbackSalonZone);
    expect(context.stats, const PlaceReviewStats());
  });

  blocTest<SalonContextViewModel, SalonContext?>(
    'the view model emits the context once it is gathered',
    setUp: () =>
        when(() => reviews.publicStats(salonId))
            .thenAnswer((_) async => Success(stats)),
    build: () => SalonContextViewModel(build(), establishmentId: salonId),
    act: (viewModel) => viewModel.load(),
    expect: () => [SalonContext(zone: manaus, salon: salon, stats: stats)],
  );

  test('an id that is not a salon asks nobody', () async {
    final context = await build()('abc');
    expect(context, SalonContext(zone: fallbackSalonZone));
    verifyNever(establishments.list);
  });

  test('the shares of the stars follow the counts', () {
    expect(stats.shares, [0.6, 0.4, 0.0, 0.0, 0.0]);
    expect(const PlaceReviewStats().shares, isNull);
    expect(const PlaceReviewStats(starCounts: [0, 0, 0, 0, 0]).shares, isNull);
    expect(const PlaceReviewStats(starCounts: [1, 2]).shares, isNull);
  });
}
