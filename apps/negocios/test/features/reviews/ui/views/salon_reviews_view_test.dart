import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/session/session_listenable.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/access/ui/views/establishments_view.dart';
import 'package:horelia_negocios/features/agenda/ui/views/agenda_view.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_review.dart';
import 'package:horelia_negocios/features/reviews/domain/entities/salon_reviews_page.dart';
import 'package:horelia_negocios/features/reviews/domain/repositories/salon_reviews_repository.dart';
import 'package:horelia_negocios/features/reviews/ui/views/salon_reviews_view.dart';
import 'package:horelia_ui/horelia_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/review_fixtures.dart';
import '../../../../helpers/test_app.dart';

class _MockRepository extends Mock implements SalonReviewsRepository;

/// NGW-05: the four states, the owner and the professional, the reply
/// sheet and the dialogs locked while they send (rule 13), the route opened
/// alone (rule 15), large text and the screen reader.
void main() {
  late _MockRepository repository;
  final patricia = salonReview('r1');
  final juliana = salonReview(
    'r2',
    author: 'Juliana M.',
    rating: 5,
    reply: reviewReply('Obrigada pelo carinho, Juliana!'),
  );
  final renata = salonReview(
    'r3',
    author: 'Renata A.',
    rating: 1,
    report: reviewReport(ReviewReportStatus.open),
  );
  final luana = salonReview(
    'r4',
    author: 'Luana M.',
    rating: 2,
    report: reviewReport(ReviewReportStatus.dismissed),
  );
  final debora = salonReview(
    'r5',
    author: 'Débora N.',
    rating: 1,
    status: SalonReviewStatus.takenDown,
    report: reviewReport(
      ReviewReportStatus.upheld,
      reason: ReviewReportReason.personalData,
    ),
  );
  final fernanda = salonReview(
    'r6',
    author: 'Fernanda L.',
    rating: 5,
    photos: const [
      ReviewPhoto(id: 'p1', path: 'a.jpg', smallPath: 'a.sm.jpg'),
      ReviewPhoto(
        id: 'p2',
        path: 'b.jpg',
        smallPath: 'b.sm.jpg',
        takenDown: true,
      ),
    ],
    reply: reviewReply().copyWith(
      public: false,
      notPublicReason: ReplyNotPublicReason.authorAccountDeleted,
    ),
  );
  final all = [patricia, juliana, renata, luana, debora, fernanda];

  setUpAll(() {
    registerFallbackValue(ReviewFilter.all);
    registerFallbackValue(ReviewReportReason.offensive);
  });

  Future<void> withRepository([Result<SalonReviewsPage>? answer]) async {
    await setUpApp();
    repository = _MockRepository();
    when(() => repository.photo(any())).thenReturn(null);
    when(() => repository.publicStats(any()))
        .thenAnswer((_) async => const Failure(NotFoundFailure()));
    when(
      () => repository.list(
        any(),
        filter: any(named: 'filter'),
        cursor: any(named: 'cursor'),
      ),
    ).thenAnswer((_) async => answer ?? Success(reviewsPage(all)));
    getIt
      ..unregister<SalonReviewsRepository>()
      ..registerSingleton<SalonReviewsRepository>(repository);
  }

  const owner = SalonReviewsView(establishmentId: DemoIds.belaFlor);

  /// Tall enough for every card of [all] to be built.
  const tallScreen = Size(1280, 4200);

  group('states', () {
    testWidgets('loading shows the skeleton', (tester) async {
      await withRepository();
      final pending = Completer<Result<SalonReviewsPage>>();
      when(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((_) => pending.future);
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.pump();
      expect(find.bySemanticsLabel('Carregando as avaliações'), findsOneWidget);
      expect(find.byType(HSkeleton), findsWidgets);
      pending.complete(Success(reviewsPage(all)));
      await tester.settle();
      expect(find.byType(HSkeleton), findsNothing);
    });

    testWidgets('empty says when they come', (tester) async {
      await withRepository(Success(reviewsPage([], average: null)));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(find.text('Ainda sem avaliações'), findsOneWidget);
      expect(
        find.text('Elas aparecem aqui depois dos atendimentos concluídos.'),
        findsOneWidget,
      );
      expect(
        find.text('As clientes veem a nota a partir de 3 avaliações.'),
        findsOneWidget,
      );
    });

    testWidgets('"Sem resposta" with nothing waiting: "Tudo respondido" and '
        '"Ver todas"', (tester) async {
      await withRepository();
      when(
        () => repository.list(
          any(),
          filter: ReviewFilter.unanswered,
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((_) async => Success(reviewsPage([])));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.bySemanticsLabel('Sem resposta, 3'));
      await tester.settle();
      expect(find.text('Tudo respondido'), findsOneWidget);
      await tester.tap(find.text('Ver todas'));
      await tester.settle();
      expect(find.text('Patrícia G.'), findsOneWidget);
    });

    testWidgets('an error offers "Tentar de novo"', (tester) async {
      await withRepository(const Failure(ServerFailure()));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(find.text('Algo deu errado do nosso lado'), findsOneWidget);
      when(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).thenAnswer((_) async => Success(reviewsPage(all)));
      await tester.tap(find.text('Tentar de novo'));
      await tester.settle();
      expect(find.text('Patrícia G.'), findsOneWidget);
    });

    testWidgets('offline says the reviews come back with the internet', (
      tester,
    ) async {
      await withRepository(const Failure(NetworkFailure()));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(find.text('Você está sem conexão'), findsOneWidget);
      expect(
        find.text('As avaliações aparecem assim que a internet voltar.'),
        findsOneWidget,
      );
    });
  });

  group('success', () {
    testWidgets('the owner sees the marks, the decisions and the actions', (
      tester,
    ) async {
      await withRepository();
      useScreen(tester, tallScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(find.text('Nota do salão'), findsOneWidget);
      expect(find.text('4,6'), findsOneWidget);
      // Three marks on the cards and the filter itself.
      expect(find.text('Sem resposta'), findsNWidgets(4));
      expect(find.text('Análise pedida'), findsOneWidget);
      expect(find.text('Análise: mantida'), findsOneWidget);
      expect(find.text('Tirada do ar'), findsOneWidget);
      expect(
        find.textContaining('Resposta do Studio Bela Flor', findRichText: true),
        findsWidgets,
      );
      expect(
        find.text(
          'A cliente excluiu a conta: esta resposta não aparece mais no app.',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('Uma foto foi tirada do ar', findRichText: true),
        findsOneWidget,
      );
      // Patrícia and Luana wait for a reply; Renata too (with the request
      // open, she is not asked for again).
      expect(find.text('Responder'), findsNWidgets(3));
      expect(find.text('Editar resposta'), findsNWidgets(2));
      expect(find.text('Pedir análise'), findsNWidgets(3));
      expect(
        find.textContaining('Pedido de 27 de nov.: ofensa', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('the professional sees the list without any button', (
      tester,
    ) async {
      await withRepository(Success(reviewsPage(all, owner: false)));
      useScreen(tester, phoneScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(
        find.text('Só a dona e a gerência respondem às avaliações.'),
        findsOneWidget,
      );
      expect(find.text('Patrícia G.'), findsOneWidget);
      expect(find.text('Responder'), findsNothing);
      expect(find.text('Pedir análise'), findsNothing);
      expect(find.text('Apagar resposta'), findsNothing);
    });

    testWidgets('the next page loads at the end of the list', (tester) async {
      await withRepository(Success(reviewsPage(all, nextCursor: 'c1')));
      when(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: 'c1',
        ),
      ).thenAnswer(
        (_) async =>
            Success(reviewsPage([salonReview('r9', author: 'Ana P.')])),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.drag(find.byType(ListView), const Offset(0, -4000));
      await tester.settle();
      expect(find.text('Ana P.'), findsOneWidget);
    });
  });

  group('reply (rule 13)', () {
    testWidgets('the side panel locks while it publishes, a double tap '
        'sends once and the card gets the reply', (tester) async {
      await withRepository();
      final pending = Completer<Result<SalonReview>>();
      when(() => repository.saveReply('r1', 'Obrigada pelo retorno!'))
          .thenAnswer((_) => pending.future);
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Responder').first);
      await tester.settle();
      expect(find.text('Responder avaliação'), findsOneWidget);
      expect(
        find.textContaining('A Patrícia recebe um aviso', findRichText: true),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Obrigada pelo retorno!');
      await tester.pump();
      expect(find.text('22/500'), findsOneWidget);

      await tester.tap(find.text('Publicar resposta'));
      await tester.pump();
      expect(find.text('Publicando…'), findsOneWidget);
      await tester.tap(find.text('Publicando…'), warnIfMissed: false);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isFalse);
      final close = tester.widget<HIconButton>(
        find.descendant(
          of: find.byType(HSidePanel),
          matching: find.byType(HIconButton),
        ),
      );
      expect(close.onPressed, isNull);
      final cancel = tester.widget<HButton>(
        find.widgetWithText(HButton, 'Cancelar'),
      );
      expect(cancel.onPressed, isNull);
      expect(
        find.text('Pedir análise'),
        findsNothing,
        reason: 'the list does not change the request while it is sent',
      );
      final popped = await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(HSidePanel), findsOneWidget);
      expect(popped, isTrue);
      // The menu and the salon switcher are off too: going away would
      // lose the answer (rule 13).
      await tester.tap(find.text('Agenda'), warnIfMissed: false);
      await tester.tap(find.text('Studio Bela Flor'), warnIfMissed: false);
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.byType(HSidePanel), findsOneWidget);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Agenda'))
            .getSemanticsData()
            .hasAction(SemanticsAction.tap),
        isFalse,
      );

      pending.complete(
        Success(
          patricia.copyWith(reply: reviewReply('Obrigada pelo retorno!')),
        ),
      );
      await tester.settle();
      verify(() => repository.saveReply(any(), any())).called(1);
      expect(find.byType(HSidePanel), findsNothing);
      expect(find.text('Obrigada pelo retorno!'), findsOneWidget);
      expect(
        find.text('Resposta publicada. A Patrícia já vê no app.'),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('r1')),
          matching: find.text('Sem resposta'),
        ),
        findsNothing,
        reason: 'the card leaves "Sem resposta"',
      );
      expect(find.bySemanticsLabel('Sem resposta, 2'), findsOneWidget);
    });

    testWidgets('an author who deleted her account is not promised a notice', (
      tester,
    ) async {
      final deleted = salonReview(
        'r9',
        author: 'Cliente da Horélia',
      ).copyWith(authorAccountDeleted: true);
      await withRepository(Success(reviewsPage([deleted, patricia])));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Responder').first);
      await tester.settle();
      expect(
        find.textContaining('recebe um aviso', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining(
          'A cliente excluiu a conta: esta resposta não aparece mais no app.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.settle();
      // With her account, the notice is promised as before.
      await tester.tap(find.text('Responder').last);
      await tester.settle();
      expect(
        find.textContaining('A Patrícia recebe um aviso', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a failure keeps the text to try again', (tester) async {
      await withRepository();
      when(() => repository.saveReply(any(), any()))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Responder').first);
      await tester.settle();
      await tester.enterText(find.byType(TextField), 'Obrigada!');
      await tester.pump();
      await tester.tap(find.text('Publicar resposta'));
      await tester.settle();
      verify(() => repository.saveReply(any(), any())).called(1);
      expect(
        find.textContaining('Não deu para publicar.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Obrigada!'), findsOneWidget);
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.enabled, isTrue);
    });

    testWidgets('a review taken down meanwhile closes into a fresh list', (
      tester,
    ) async {
      await withRepository();
      when(() => repository.saveReply(any(), any())).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: SalonReviewCodes.reviewNotPublished),
        ),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Responder').first);
      await tester.settle();
      await tester.enterText(find.byType(TextField), 'Obrigada!');
      await tester.pump();
      await tester.tap(find.text('Publicar resposta'));
      await tester.settle();
      expect(
        find.textContaining(
          'Esta avaliação saiu do ar e não aceita mais resposta nem pedido.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      final publish = tester.widget<HButton>(
        find.widgetWithText(HButton, 'Publicar resposta'),
      );
      expect(publish.onPressed, isNull, reason: 'trying again cannot work');
      await tester.enterText(find.byType(TextField), 'Obrigada de novo!');
      await tester.pump();
      expect(
        tester
            .widget<HButton>(find.widgetWithText(HButton, 'Publicar resposta'))
            .onPressed,
        isNull,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.settle();
      verify(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).called(2);
    });

    testWidgets('on a phone the reply is a sheet; editing keeps the text', (
      tester,
    ) async {
      await withRepository();
      when(() => repository.saveReply('r2', 'Volte sempre!')).thenAnswer(
        (_) async =>
            Success(juliana.copyWith(reply: reviewReply('Volte sempre!'))),
      );
      useScreen(tester, phoneScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Editar resposta').first);
      await tester.settle();
      expect(find.text('Obrigada pelo carinho, Juliana!'), findsWidgets);
      expect(
        find.textContaining('sem um aviso novo', findRichText: true),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Volte sempre!');
      await tester.pump();
      await tester.tap(find.text('Publicar resposta'));
      await tester.settle();
      expect(find.text('Resposta atualizada.'), findsOneWidget);
      expect(find.text('Volte sempre!'), findsOneWidget);
    });
  });

  group('dialogs (rule 13)', () {
    testWidgets('"Apagar resposta" locks while it removes', (tester) async {
      await withRepository();
      final pending = Completer<Result<SalonReview>>();
      when(() => repository.deleteReply('r2'))
          .thenAnswer((_) => pending.future);
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Apagar resposta').first);
      await tester.settle();
      expect(find.text('Apagar a resposta?'), findsOneWidget);
      await tester.tap(find.widgetWithText(HButton, 'Apagar resposta').last);
      await tester.pump();
      expect(find.text('Apagando…'), findsOneWidget);
      final keep = tester.widget<HButton>(
        find.widgetWithText(HButton, 'Manter resposta'),
      );
      expect(keep.onPressed, isNull);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Apagar a resposta?'), findsOneWidget);
      pending.complete(Success(juliana.copyWith(reply: null)));
      await tester.settle();
      verify(() => repository.deleteReply('r2')).called(1);
      expect(find.text('Apagar a resposta?'), findsNothing);
      expect(find.text('Resposta apagada.'), findsOneWidget);
      expect(find.text('Obrigada pelo carinho, Juliana!'), findsNothing);
    });

    testWidgets('"Pedir análise": "Outro" needs the note, then sends once', (
      tester,
    ) async {
      await withRepository();
      final pending = Completer<Result<ReviewReport>>();
      when(
        () => repository.requestAnalysis(
          'r1',
          ReviewReportReason.other,
          note: 'Não é nossa cliente',
        ),
      ).thenAnswer((_) => pending.future);
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Pedir análise').first);
      await tester.settle();
      expect(
        find.textContaining(
          'A avaliação continua no ar até a Horélia decidir.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Outro motivo'));
      await tester.settle();
      await tester.tap(find.text('Enviar pedido'));
      await tester.settle();
      expect(
        find.text('Obrigatório quando o motivo é “Outro”.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Não é nossa cliente');
      await tester.pump();
      await tester.tap(find.text('Enviar pedido'));
      await tester.pump();
      expect(find.text('Enviando…'), findsOneWidget);
      await tester.tap(find.text('Enviando…'), warnIfMissed: false);
      await tester.tap(find.text('Ofensa ou xingamento'), warnIfMissed: false);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.text('Enviando…'), findsOneWidget);
      pending.complete(Success(reviewReport(ReviewReportStatus.open)));
      await tester.settle();
      verify(
        () =>
            repository.requestAnalysis(any(), any(), note: any(named: 'note')),
      ).called(1);
      expect(
        find.text(
          'Pedido enviado. A avaliação segue no ar até a Horélia decidir.',
        ),
        findsOneWidget,
      );
      expect(find.text('Análise pedida'), findsNWidgets(2));
    });

    testWidgets('a kept review cannot be asked again: the refusal shows and '
        'the list is read again', (tester) async {
      await withRepository();
      when(
        () =>
            repository.requestAnalysis(any(), any(), note: any(named: 'note')),
      ).thenAnswer(
        (_) async => const Failure(
          ConflictFailure(code: SalonReviewCodes.reportAlreadyDecided),
        ),
      );
      useScreen(tester, wideScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      await tester.tap(find.text('Pedir análise').first);
      await tester.settle();
      await tester.tap(find.text('Propaganda ou link'));
      await tester.pump();
      await tester.tap(find.text('Enviar pedido'));
      await tester.settle();
      expect(
        find.textContaining(
          'A Horélia já analisou esta avaliação e a manteve. Não dá para '
          'pedir de novo.',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text('Cancelar'));
      await tester.pump();
      await tester.tap(find.text('Cancelar'));
      await tester.settle();
      expect(find.text('Enviar pedido'), findsNothing);
      verify(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      ).called(2);
    });
  });

  group('route', () {
    testWidgets('opened alone by a link it has its ways out (rule 15)', (
      tester,
    ) async {
      await withRepository();
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: const ReviewsRoute(establishmentId: DemoIds.belaFlor)
            .location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.byType(SalonReviewsView), findsOneWidget);
      expect(find.text('Studio Bela Flor'), findsOneWidget);
      await tester.tap(find.text('Agenda'));
      await tester.settle();
      expect(find.byType(AgendaPage), findsOneWidget);
      // And from the agenda back to the reviews.
      await tester.tap(find.text('Avaliações'));
      await tester.settle();
      expect(find.byType(SalonReviewsView), findsOneWidget);
    });

    testWidgets('a salon she has no access to offers another salon', (
      tester,
    ) async {
      await withRepository(const Failure(PermissionFailure()));
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: const ReviewsRoute(
          establishmentId: '7b1e0c62-4f0a-4c39-9a51-00000000ffff',
        ).location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text('Sem acesso a este salão'), findsOneWidget);
      await tester.tap(find.text('Escolher outro salão'));
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);
    });

    testWidgets('a link with an id that is not a salon says not found and '
        'offers another salon (rule 15)', (tester) async {
      await withRepository();
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: const ReviewsRoute(establishmentId: 'abc').location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text('Não encontramos esta página'), findsOneWidget);
      expect(find.text('Tentar de novo'), findsNothing);
      verifyNever(
        () => repository.list(
          any(),
          filter: any(named: 'filter'),
          cursor: any(named: 'cursor'),
        ),
      );
      await tester.tap(find.text('Escolher outro salão'));
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);
    });

    testWidgets('an error that trying again may not fix still has a way out', (
      tester,
    ) async {
      await withRepository(const Failure(ServerFailure()));
      await getIt<SessionListenable>().start();
      useScreen(tester, wideScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: const ReviewsRoute(establishmentId: DemoIds.belaFlor)
            .location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      expect(find.text('Tentar de novo'), findsOneWidget);
      await tester.tap(find.text('Escolher outro salão'));
      await tester.settle();
      expect(find.byType(EstablishmentsView), findsOneWidget);
    });

    testWidgets('on a phone the tabs go to the agenda', (tester) async {
      await withRepository();
      await getIt<SessionListenable>().start();
      useScreen(tester, phoneScreen);
      final router = createRouter(
        session: getIt<SessionListenable>(),
        initialLocation: const ReviewsRoute(establishmentId: DemoIds.belaFlor)
            .location,
      );
      addTearDown(router.dispose);
      await tester.pumpRouter(router);
      await tester.settle();
      await tester.tap(find.text('Agenda'));
      await tester.settle();
      expect(find.byType(AgendaPage), findsOneWidget);
    });
  });

  group('accessibility', () {
    testWidgets('large text (2.0) on a phone fits without errors', (
      tester,
    ) async {
      await withRepository();
      useScreen(tester, phoneScreen);
      await tester.pumpApp(owner, textScale: 2);
      await tester.settle();
      expect(tester.takeException(), isNull);
      expect(find.text('Patrícia G.'), findsOneWidget);
      await tester.tap(find.text('Responder').first);
      await tester.settle();
      expect(tester.takeException(), isNull);
      expect(find.text('Publicar resposta'), findsOneWidget);
    });

    testWidgets('the screen reader hears the stars, the count and whose '
        'review each button acts on', (tester) async {
      await withRepository();
      final semantics = tester.ensureSemantics();
      useScreen(tester, tallScreen);
      await tester.pumpApp(owner);
      await tester.settle();
      expect(find.bySemanticsLabel(RegExp('3 de 5 estrelas')), findsWidgets);
      expect(
        find.bySemanticsLabel('Avaliações, 3 sem resposta'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Responder: avaliação de Patrícia G.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Pedir análise: avaliação de Patrícia G.'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('^Nota do salão 4,6')),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel(RegExp('Foto tirada do ar')),
        findsOneWidget,
      );
      semantics.dispose();
    });
  });
}
