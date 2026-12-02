import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/reply_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_state.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/report_view_model.dart';
import 'package:horelia_negocios/features/reviews/ui/view_models/salon_identity_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/review_fixtures.dart';

class _MockRepository extends Mock implements SalonReviewsRepository;

class _MockEstablishments extends Mock implements EstablishmentsRepository;

void main() {
  late _MockRepository repository;
  final review = salonReview('r1');
  final replied = review.copyWith(reply: reviewReply('Obrigada, Patrícia!'));

  setUpAll(() => registerFallbackValue(ReviewReportReason.offensive));

  setUp(() => repository = _MockRepository());

  group('ReplyViewModel', () {
    ReplyViewModel build({String? current}) =>
        ReplyViewModel(repository, reviewId: 'r1', current: current);

    test('starts with the reply it has, and sends only 1 to 500', () {
      final viewModel = build(current: 'Obrigada!');
      expect(viewModel.text, 'Obrigada!');
      expect(viewModel.canSend, isTrue);
      viewModel.edit('   ');
      expect(viewModel.canSend, isFalse);
      viewModel.edit('a' * 501);
      expect(viewModel.canSend, isFalse);
      viewModel.edit('a' * 500);
      expect(viewModel.canSend, isTrue);
    });

    blocTest<ReplyViewModel, ReplyState>(
      'publishes the clean text once',
      setUp: () =>
          when(() => repository.saveReply('r1', 'Obrigada, Patrícia!'))
              .thenAnswer((_) async => Success(replied)),
      build: build,
      act: (viewModel) async {
        viewModel.edit(' Obrigada, Patrícia! ');
        await viewModel.publish();
      },
      expect: () => [
        const ReplyState.editing(text: ' Obrigada, Patrícia! '),
        const ReplyState.sending(text: ' Obrigada, Patrícia! '),
        ReplyState.saved(review: replied, edited: false),
      ],
    );

    test('a double tap publishes once (rule 13)', () async {
      final answer = Completer<Result<SalonReview>>();
      when(() => repository.saveReply(any(), any()))
          .thenAnswer((_) => answer.future);
      final viewModel = build()..edit('Obrigada!');
      final first = viewModel.publish();
      expect(viewModel.busy, isTrue);
      final second = viewModel.publish();
      viewModel.edit('mudou');
      expect(viewModel.text, 'Obrigada!', reason: 'the field is locked');
      answer.complete(Success(replied));
      await Future.wait([first, second]);
      verify(() => repository.saveReply(any(), any())).called(1);
      await viewModel.close();
    });

    blocTest<ReplyViewModel, ReplyState>(
      'a failure keeps the text to try again',
      setUp: () =>
          when(() => repository.saveReply(any(), any()))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () => build(current: 'Obrigada!'),
      act: (viewModel) => viewModel.publish(),
      expect: () => [
        const ReplyState.sending(text: 'Obrigada!'),
        const ReplyState.editing(text: 'Obrigada!', failure: NetworkFailure()),
      ],
    );

    blocTest<ReplyViewModel, ReplyState>(
      'an edit says it was an edit',
      setUp: () =>
          when(() => repository.saveReply(any(), any()))
              .thenAnswer((_) async => Success(replied)),
      build: () => build(current: 'Obrigada!'),
      act: (viewModel) => viewModel.publish(),
      skip: 1,
      expect: () => [ReplyState.saved(review: replied, edited: true)],
    );

    blocTest<ReplyViewModel, ReplyState>(
      'an empty text sends nothing',
      build: build,
      act: (viewModel) => viewModel.publish(),
      expect: () => <ReplyState>[],
      verify: (_) => verifyNever(() => repository.saveReply(any(), any())),
    );

    blocTest<ReplyViewModel, ReplyState>(
      'removes the reply',
      setUp: () =>
          when(() => repository.deleteReply('r1'))
              .thenAnswer((_) async => Success(review)),
      build: () => build(current: 'Obrigada!'),
      act: (viewModel) async {
        await viewModel.delete();
        // Already removed: nothing more.
        await viewModel.delete();
        await viewModel.publish();
        viewModel.edit('x');
      },
      expect: () => [
        const ReplyState.deleting(text: 'Obrigada!'),
        ReplyState.deleted(review: review),
      ],
      verify: (viewModel) {
        expect(viewModel.text, isEmpty);
        expect(viewModel.busy, isFalse);
      },
    );

    blocTest<ReplyViewModel, ReplyState>(
      'a failed removal keeps the reply',
      setUp: () => when(() => repository.deleteReply('r1')).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
        ),
      ),
      build: () => build(current: 'Obrigada!'),
      act: (viewModel) => viewModel.delete(),
      expect: () => [
        const ReplyState.deleting(text: 'Obrigada!'),
        const ReplyState.editing(
          text: 'Obrigada!',
          failure: ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
        ),
      ],
    );
  });

  group('ReportViewModel', () {
    ReportViewModel build() => ReportViewModel(repository, reviewId: 'r1');
    final open = reviewReport(ReviewReportStatus.open);

    blocTest<ReportViewModel, ReportState>(
      'without a reason nothing is sent',
      build: build,
      act: (viewModel) => viewModel.submit(),
      expect: () => <ReportState>[],
    );

    blocTest<ReportViewModel, ReportState>(
      'sends the reason once and answers the request',
      setUp: () => when(
        () => repository.requestAnalysis('r1', ReviewReportReason.offensive),
      ).thenAnswer((_) async => Success(open)),
      build: build,
      act: (viewModel) async {
        viewModel.choose(ReviewReportReason.offensive);
        await viewModel.submit();
      },
      expect: () => [
        const ReportState.editing(reason: ReviewReportReason.offensive),
        const ReportState.sending(
          reason: ReviewReportReason.offensive,
          note: '',
        ),
        ReportState.sent(report: open),
      ],
    );

    blocTest<ReportViewModel, ReportState>(
      '"Outro" needs the note: missing, too short, then sent',
      setUp: () => when(
        () => repository.requestAnalysis(
          'r1',
          ReviewReportReason.other,
          note: 'Não é nossa cliente',
        ),
      ).thenAnswer((_) async => Success(open)),
      build: build,
      act: (viewModel) async {
        viewModel.choose(ReviewReportReason.other);
        await viewModel.submit();
        viewModel
          ..editNote('curta')
          ..editNote(' Não é nossa cliente ');
        await viewModel.submit();
      },
      expect: () => [
        const ReportState.editing(reason: ReviewReportReason.other),
        const ReportState.editing(
          reason: ReviewReportReason.other,
          noteError: ReportNoteError.missing,
        ),
        const ReportState.editing(
          reason: ReviewReportReason.other,
          note: 'curta',
          noteError: ReportNoteError.tooShort,
        ),
        const ReportState.editing(
          reason: ReviewReportReason.other,
          note: ' Não é nossa cliente ',
        ),
        const ReportState.sending(
          reason: ReviewReportReason.other,
          note: ' Não é nossa cliente ',
        ),
        ReportState.sent(report: open),
      ],
    );

    blocTest<ReportViewModel, ReportState>(
      'a refusal keeps the reason and the note; nothing changes while sent',
      setUp: () =>
          when(
            () => repository.requestAnalysis(
              any(),
              any(),
              note: any(named: 'note'),
            ),
          ).thenAnswer(
            (_) async => const Failure(
              ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided),
            ),
          ),
      build: build,
      act: (viewModel) async {
        viewModel.choose(ReviewReportReason.advertising);
        await viewModel.submit();
      },
      expect: () => [
        const ReportState.editing(reason: ReviewReportReason.advertising),
        const ReportState.sending(
          reason: ReviewReportReason.advertising,
          note: '',
        ),
        const ReportState.editing(
          reason: ReviewReportReason.advertising,
          failure: ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided),
        ),
      ],
    );

    test(
      'a double tap sends once and the dialog is locked (rule 13)',
      () async {
        final answer = Completer<Result<ReviewReport>>();
        when(
          () => repository.requestAnalysis(
            any(),
            any(),
            note: any(named: 'note'),
          ),
        ).thenAnswer((_) => answer.future);
        final viewModel = build()..choose(ReviewReportReason.offensive);
        final first = viewModel.submit();
        expect(viewModel.busy, isTrue);
        final second = viewModel.submit();
        viewModel
          ..choose(ReviewReportReason.other)
          ..editNote('mudou');
        expect(viewModel.reason, ReviewReportReason.offensive);
        expect(viewModel.note, isEmpty);
        answer.complete(Success(open));
        await Future.wait([first, second]);
        expect(viewModel.reason, ReviewReportReason.offensive);
        expect(viewModel.note, isEmpty);
        verify(
          () => repository.requestAnalysis(
            any(),
            any(),
            note: any(named: 'note'),
          ),
        ).called(1);
        await viewModel.close();
      },
    );
  });

  group('SalonIdentityViewModel', () {
    late _MockEstablishments establishments;
    const salon = MyEstablishment(
      id: 'e1',
      name: 'Studio Bela Flor',
      status: EstablishmentStatus.approved,
      role: MembershipRole.owner,
      accentColor: 0xFF5B7F68,
    );

    setUp(() => establishments = _MockEstablishments());

    blocTest<SalonIdentityViewModel, MyEstablishment?>(
      'finds the salon among hers',
      setUp: () => when(establishments.list).thenAnswer(
        (_) async => const Success(MyEstablishments(establishments: [salon])),
      ),
      build: () =>
          SalonIdentityViewModel(establishments, establishmentId: 'e1'),
      act: (viewModel) => viewModel.load(),
      expect: () => [salon],
    );

    blocTest<SalonIdentityViewModel, MyEstablishment?>(
      'a failure leaves the neutral salon',
      setUp: () =>
          when(establishments.list)
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: () =>
          SalonIdentityViewModel(establishments, establishmentId: 'e1'),
      act: (viewModel) => viewModel.load(),
      expect: () => <MyEstablishment?>[],
    );
  });
}
