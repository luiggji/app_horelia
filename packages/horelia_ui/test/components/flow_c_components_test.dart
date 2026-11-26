import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

/// A photo of the demonstration kit, copied to `test/assets` for the goldens.
/// Read at once: a `FileImage` would wait forever for the file in a widget
/// test.
ImageProvider _photo(String name) =>
    MemoryImage(File('test/assets/$name.jpg').readAsBytesSync());

void _noop() {}

/// The colors of the three salons of DS-02.
const Color _sage = Color(0xFF5E7A64);
const Color _terracotta = Color(0xFFA4573F);
const Color _teal = Color(0xFF2F5D73);

void main() {
  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Abas',
        stage(
          width: 390,
          Column(
            spacing: 12,
            children: [
              HTabs(
                labels: const ['Serviços', 'Equipe', 'Avaliações', 'Sobre'],
                currentIndex: 0,
                onSelected: (_) {},
                semanticLabel: 'Seções do lugar',
              ),
              HTabs(
                labels: const ['Serviços', 'Equipe', 'Avaliações', 'Sobre'],
                currentIndex: 2,
                onSelected: (_) {},
              ),
            ],
          ),
        ),
      ),
      (
        'Identidade do salão',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              const Wrap(
                spacing: 12,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  HSalonLogo(initials: 'BF', accent: _sage, size: 20),
                  HSalonLogo(initials: 'BF', accent: _sage, size: 24),
                  HSalonLogo(initials: 'BF', accent: _sage),
                  HSalonLogo(initials: 'BF', accent: _sage, size: 32),
                  HSalonLogo(initials: 'BF', accent: _sage, size: 44),
                  HSalonLogo(
                    initials: 'BF',
                    accent: _sage,
                    size: 64,
                    onCover: true,
                  ),
                  HSalonLogo(initials: 'ED', accent: _terracotta, size: 44),
                  HSalonLogo(initials: 'AÍ', accent: _teal, size: 44),
                  // A color too light to read is darkened for the letters.
                  HSalonLogo(
                    initials: 'Aa',
                    accent: Color(0xFFE3B04B),
                    size: 44,
                  ),
                ],
              ),
              Row(
                spacing: 16,
                children: [
                  HPersonPhoto(
                    image: _photo('avatar-marina'),
                    ringColor: _sage,
                    size: 32,
                  ),
                  HPersonPhoto(
                    image: _photo('avatar-marina'),
                    ringColor: _sage,
                  ),
                  HPersonPhoto(
                    image: _photo('avatar-marina'),
                    ringColor: _sage,
                    size: 96,
                    raised: true,
                  ),
                  const HInitials(initials: 'JM'),
                ],
              ),
              const HCategoryTitle(title: 'Cabelo', accent: _sage),
              const HSalonPhrase(
                phrase: 'Beleza com calma, do seu jeito.',
                text:
                    'Um salão acolhedor no centro, para cuidar do cabelo e '
                    'das unhas sem pressa.',
                accent: _sage,
              ),
            ],
          ),
        ),
      ),
      (
        'Cartão de serviço',
        stage(
          width: 382,
          Column(
            spacing: 8,
            children: [
              HServiceCard(
                image: _photo('servico-escova-modelada'),
                name: 'Escova modelada',
                duration: '45 min',
                price: r'R$ 60,00',
                selected: true,
                toggleLabel: 'Tirar Escova modelada',
                onToggle: _noop,
                onOpen: _noop,
              ),
              HServiceCard(
                image: _photo('servico-manicure'),
                name: 'Progressiva',
                duration: '2h30',
                price: r'R$ 180,00',
                pricePrefix: 'a partir de',
                selected: false,
                toggleLabel: 'Adicionar Progressiva',
                onToggle: _noop,
                onOpen: _noop,
              ),
            ],
          ),
        ),
      ),
      (
        'Opções',
        stage(
          width: 382,
          Column(
            spacing: 12,
            children: [
              HListGroup(
                children: [
                  HOptionRow(
                    label: 'Curto',
                    detail: '2h',
                    value: r'R$ 180,00',
                    selected: false,
                    onPressed: () {},
                  ),
                  HOptionRow(
                    label: 'Médio',
                    detail: '2h30',
                    value: r'R$ 220,00',
                    selected: true,
                    onPressed: () {},
                  ),
                ],
              ),
              HListGroup(
                children: [
                  HOptionRow(
                    kind: HOptionKind.check,
                    label: 'Hidratação',
                    detail: '20 min',
                    value: r'+ R$ 40,00',
                    selected: false,
                    onPressed: () {},
                  ),
                  HOptionRow(
                    kind: HOptionKind.check,
                    label: 'Finalização',
                    detail: '15 min',
                    value: r'+ R$ 25,00',
                    selected: true,
                    onPressed: () {},
                  ),
                ],
              ),
              const HAlert(
                lead: 'Antes de vir:',
                message: 'venha com o cabelo lavado e sem creme.',
              ),
            ],
          ),
        ),
      ),
      (
        'Profissional na equipe',
        stage(
          width: 382,
          Column(
            spacing: 12,
            children: [
              HProfessionalCard(
                photo: _photo('avatar-marina'),
                ringColor: _sage,
                name: 'Ana Paula',
                role: 'Cabeleireira · cor e cachos',
                nextSlot: 'Hoje às 15:00',
                portfolio: [
                  _photo('nicho-cabelo'),
                  _photo('nicho-maquiagem'),
                  _photo('servico-escova-modelada'),
                ],
                morePhotos: 9,
                portfolioLabel: 'Ver o portfólio da Ana Paula, 12 fotos',
                profileLabel: 'Ver perfil e portfólio',
                onProfile: _noop,
                actionLabel: 'Agendar',
                actionSemanticLabel: 'Agendar com Ana Paula',
                onAction: _noop,
              ),
              HProfessionalCard(
                photo: _photo('avatar-marina'),
                ringColor: _sage,
                name: 'Carol',
                role: 'Designer de sobrancelhas',
                nextSlot: 'Amanhã às 09:00',
                nextSlotSoon: false,
                profileLabel: 'Ver perfil',
                onProfile: _noop,
                actionLabel: 'Agendar',
                onAction: _noop,
              ),
            ],
          ),
        ),
      ),
      (
        'Profissional para escolher',
        stage(
          width: 382,
          Column(
            spacing: 12,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: HProfessionalOption(
                      photo: _photo('avatar-marina'),
                      ringColor: _sage,
                      name: 'Ana Paula',
                      role: 'Cor e cachos',
                      nextSlot: 'Hoje às 15:00',
                      selected: true,
                      onPressed: _noop,
                    ),
                  ),
                  Expanded(
                    child: HProfessionalOption(
                      photo: _photo('avatar-marina'),
                      ringColor: _sage,
                      name: 'Juliana',
                      role: 'Cortes e escovas',
                      nextSlot: 'Amanhã às 10:00',
                      nextSlotSoon: false,
                      selected: false,
                      onPressed: _noop,
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: HPortfolioThumb(
                      image: _photo('nicho-cabelo'),
                      tag: 'Mechas',
                      semanticLabel: 'Mechas cor de mel',
                      onPressed: _noop,
                    ),
                  ),
                  Expanded(
                    child: HPortfolioThumb(
                      image: _photo('nicho-maquiagem'),
                      tag: 'Penteado',
                      semanticLabel: 'Penteado meio preso',
                      onPressed: _noop,
                    ),
                  ),
                  Expanded(
                    child: HPortfolioThumb(
                      image: _photo('nicho-unhas'),
                      semanticLabel: 'Unhas em gel',
                      onPressed: _noop,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Nota e avaliações',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              const HRatingLine(
                rating: '4,9',
                detail: '(128 avaliações) · 450 m',
                semanticLabel: 'Nota 4,9 de 5, 128 avaliações, a 450 m',
              ),
              const HRatingLine(detail: '450 m'),
              const HRatingSummary(
                average: '4,9',
                stars: 5,
                countLabel: '128 avaliações',
                distribution: [0.86, 0.10, 0.03, 0.01, 0],
                semanticLabel: 'Nota 4,9 de 5, com 128 avaliações',
              ),
              HReviewCard(
                initials: 'JM',
                author: 'Juliana M.',
                meta: '2 de nov. · Manicure em gel',
                rating: 5,
                ratingLabel: '5 de 5 estrelas',
                text:
                    'A Bianca é muito caprichosa. O esmalte durou três '
                    'semanas sem lascar.',
                photos: [_photo('servico-manicure'), _photo('nicho-unhas')],
                photoLabels: const ['Unhas em gel rosadas'],
                replyTitle: 'Resposta do Studio Bela Flor',
                reply: 'Obrigada pelo carinho, Juliana!',
                accent: _sage,
              ),
              const HReviewCard(
                initials: 'CT',
                author: 'Camila T.',
                meta: '19 de out. · Progressiva',
                rating: 4,
                ratingLabel: '4 de 5 estrelas',
                text: 'Resultado ótimo, só com um pequeno atraso.',
              ),
            ],
          ),
        ),
      ),
      (
        'Sobre o lugar',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              HListGroup(
                children: [
                  HSettingsRow(
                    compact: true,
                    strongTitle: true,
                    icon: HoreliaIcons.chat,
                    title: 'Tirar uma dúvida pelo WhatsApp',
                    subtitle: 'Para agendar, use o app.',
                    external: true,
                    onPressed: () {},
                  ),
                  HSettingsRow(
                    compact: true,
                    strongTitle: true,
                    icon: HoreliaIcons.instagram,
                    title: '@studiobelaflor',
                    titleDetail: 'no Instagram',
                    external: true,
                    onPressed: () {},
                  ),
                ],
              ),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  HInfoPill(icon: HoreliaIcons.wifi, label: 'Wi-Fi'),
                  HInfoPill(icon: HoreliaIcons.coffee, label: 'Café'),
                  HInfoPill(
                    icon: HoreliaIcons.parking,
                    label: 'Estacionamento',
                  ),
                  HInfoPill(icon: HoreliaIcons.accessible, label: 'Acessível'),
                ],
              ),
              const HListGroup(
                children: [
                  HSettingsRow(
                    compact: true,
                    strongTitle: true,
                    icon: HoreliaIcons.card,
                    title: 'Você paga no salão, depois do atendimento',
                    subtitle: 'Aceita Pix, cartão e dinheiro.',
                  ),
                ],
              ),
              const HListGroup(
                children: [
                  HSettingsRow(
                    compact: true,
                    icon: HoreliaIcons.noSlots,
                    title: 'Cancele ou remarque até 24 h antes',
                  ),
                  HSettingsRow(
                    compact: true,
                    icon: HoreliaIcons.time,
                    title: 'Tolerância de atraso: 15 min',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Sobre foto',
        stage(
          width: 382,
          ClipRRect(
            borderRadius: HoreliaRadii.cardRadius,
            child: SizedBox(
              height: 160,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: _photo('lugar-studio-bela-flor'),
                    fit: BoxFit.cover,
                  ),
                  const Positioned(
                    left: 8,
                    top: 8,
                    child: Row(
                      children: [
                        HPhotoButton(
                          icon: HoreliaIcons.back,
                          label: 'Voltar',
                          onPressed: _noop,
                        ),
                        HPhotoButton(
                          icon: HoreliaIcons.share,
                          label: 'Compartilhar',
                          onPressed: _noop,
                        ),
                        HPhotoButton(
                          icon: HoreliaIcons.favoriteOn,
                          label: 'Tirar dos favoritos',
                          toggled: true,
                          color: Color(0xFFB63B64),
                          onPressed: _noop,
                        ),
                      ],
                    ),
                  ),
                  const Positioned(
                    right: 16,
                    top: 20,
                    child: HPhotoCounter(
                      icon: HoreliaIcons.image,
                      label: '1/8',
                      semanticLabel: 'Foto 1 de 8',
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 16,
                    child: Center(child: HPhotoDots(count: 12, current: 2)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ]),
  );

  group('flow C component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'flow C components$suffix',
          fileName: 'flow_c_components$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('flow C components', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );

    testWidgets('the tabs answer with the tapped one and mark the active', (
      tester,
    ) async {
      int? tapped;
      await pump(
        tester,
        HTabs(
          labels: const ['Serviços', 'Equipe', 'Avaliações', 'Sobre'],
          currentIndex: 1,
          onSelected: (index) => tapped = index,
          semanticLabel: 'Seções do lugar',
        ),
      );

      await tester.tap(find.text('Avaliações'));

      expect(tapped, 2);
      expect(
        tester.getSemantics(find.text('Equipe')),
        isSemantics(label: 'Equipe', isSelected: true, isButton: true),
      );
      expect(
        tester.getSize(find.byType(HTabs)).height,
        HoreliaSizes.touchTarget,
      );
      expect(find.bySemanticsLabel('Seções do lugar'), findsOneWidget);
    });

    testWidgets('each tab is at least 48 wide to the touch, names in place', (
      tester,
    ) async {
      int? tapped;
      await pump(
        tester,
        HTabs(
          labels: const ['Serviços', 'Equipe', 'Avaliações', 'Sobre'],
          currentIndex: 0,
          onSelected: (index) => tapped = index,
        ),
      );

      for (final label in ['Serviços', 'Equipe', 'Avaliações', 'Sobre']) {
        final tab = find.ancestor(
          of: find.text(label),
          matching: find.byType(HPressable),
        );
        expect(
          tester.getSize(tab).width,
          greaterThanOrEqualTo(HoreliaSizes.touchTarget),
          reason: label,
        );
      }
      // The names stay where the design puts them: the first at the margin
      // of the screen, the others 28 apart.
      final tabs = tester.getTopLeft(find.byType(HTabs)).dx;
      expect(
        tester.getTopLeft(find.text('Serviços')).dx - tabs,
        HoreliaSpacing.listMargin,
      );
      expect(
        tester.getTopLeft(find.text('Equipe')).dx -
            tester.getTopRight(find.text('Serviços')).dx,
        28,
      );

      // The space between two names is not dead: it belongs to the nearest.
      final afterEquipe = tester.getRect(find.text('Equipe')).centerRight;
      await tester.tapAt(afterEquipe + const Offset(6, 0));
      expect(tapped, 1);
      await tester.tapAt(afterEquipe + const Offset(22, 0));
      expect(tapped, 2);
    });

    test('the tabs grow with the text', () {
      expect(HTabs.heightFor(TextScaler.noScaling), HoreliaSizes.touchTarget);
      expect(HTabs.heightFor(const TextScaler.linear(2)), 64);
    });

    test('a salon color too light to read is darkened, a dark one kept', () {
      const surface = Color(0xFFFFFDFB);
      const light = Color(0xFFE3B04B);

      final readable = HSalonAccent.readable(light, surface);

      expect(
        HoreliaColors.contrastRatio(readable, surface),
        greaterThanOrEqualTo(HSalonAccent.minContrast),
      );
      expect(readable, isNot(light));
      expect(
        HSalonAccent.readable(_teal, surface).toARGB32(),
        _teal.toARGB32(),
      );
      // White can only become black.
      expect(
        HoreliaColors.contrastRatio(
          HSalonAccent.readable(const Color(0xFFFFFFFF), surface),
          surface,
        ),
        greaterThanOrEqualTo(HSalonAccent.minContrast),
      );
    });

    testWidgets('the salon logo shows the image instead of the initials', (
      tester,
    ) async {
      await pump(
        tester,
        HSalonLogo(
          initials: 'BF',
          accent: _sage,
          image: _photo('nicho-cabelo'),
        ),
      );

      expect(find.text('BF'), findsNothing);
    });

    testWidgets('a service card opens from the texts and toggles apart', (
      tester,
    ) async {
      var opened = 0;
      var toggled = 0;
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: HServiceCard(
            image: _photo('servico-manicure'),
            name: 'Manicure em gel',
            duration: '1h15',
            price: r'R$ 85,00',
            selected: false,
            toggleLabel: 'Adicionar Manicure em gel',
            onToggle: () => toggled++,
            onOpen: () => opened++,
          ),
        ),
      );

      await tester.tap(find.text('Manicure em gel'));
      expect((opened, toggled), (1, 0));
      await tester.tap(find.bySemanticsLabel('Adicionar Manicure em gel'));
      expect((opened, toggled), (1, 1));
      expect(
        tester.getSemantics(find.byType(HAddButton)),
        isSemantics(
          label: 'Adicionar Manicure em gel',
          isButton: true,
          hasToggledState: true,
        ),
      );
      expect(
        tester.getSize(find.byType(HAddButton)),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('the add button reads as on once chosen and can be off', (
      tester,
    ) async {
      await pump(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HAddButton(selected: true, label: 'Tirar Corte', onPressed: _noop),
            HAddButton(selected: false, label: 'Indisponível', onPressed: null),
          ],
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Tirar Corte')),
        isSemantics(
          label: 'Tirar Corte',
          isButton: true,
          hasToggledState: true,
          isToggled: true,
        ),
      );
      expect(find.byIcon(HoreliaIcons.selected), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.add), findsOneWidget);
    });

    testWidgets('an option row reads as checked and calls back', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: HOptionRow(
            label: 'Médio',
            detail: '2h30',
            value: r'R$ 220,00',
            selected: true,
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Médio'));

      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(HOptionRow)),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    });

    testWidgets('a professional card leads to her page and to booking', (
      tester,
    ) async {
      var profile = 0;
      var booked = 0;
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: HProfessionalCard(
            photo: _photo('avatar-marina'),
            ringColor: _sage,
            name: 'Ana Paula',
            role: 'Cabeleireira · cor e cachos',
            nextSlot: 'Hoje às 15:00',
            portfolio: [_photo('nicho-cabelo'), _photo('nicho-unhas')],
            portfolioLabel: 'Ver o portfólio da Ana Paula, 2 fotos',
            profileLabel: 'Ver perfil e portfólio',
            onProfile: () => profile++,
            actionLabel: 'Agendar',
            actionSemanticLabel: 'Agendar com Ana Paula',
            onAction: () => booked++,
          ),
        ),
      );

      await tester.tap(find.text('Ver perfil e portfólio'));
      await tester.tap(
        find.bySemanticsLabel('Ver o portfólio da Ana Paula, 2 fotos'),
      );
      await tester.tap(find.text('Agendar'));

      expect((profile, booked), (2, 1));
      expect(find.bySemanticsLabel('Agendar com Ana Paula'), findsOneWidget);
    });

    testWidgets('a professional to choose reads as checked', (tester) async {
      var taps = 0;
      await pump(
        tester,
        SizedBox(
          width: 170,
          child: HProfessionalOption(
            photo: _photo('avatar-marina'),
            ringColor: _sage,
            name: 'Ana Paula',
            selected: true,
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Ana Paula'));

      expect(taps, 1);
      expect(
        tester.getSemantics(find.byType(HProfessionalOption)),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
    });

    testWidgets('a professional to choose shows her name and role whole', (
      tester,
    ) async {
      const name = 'Maria Aparecida dos Santos Albuquerque';
      const role = 'Cabeleireira, colorista e especialista em cachos';
      await pump(
        tester,
        SizedBox(
          width: 170,
          child: HProfessionalOption(
            photo: _photo('avatar-marina'),
            ringColor: _sage,
            name: name,
            role: role,
            selected: false,
            onPressed: () {},
          ),
        ),
      );

      // Never an ellipsis on a name or a role (design-system 5f).
      for (final text in [name, role]) {
        final widget = tester.widget<Text>(find.text(text));
        expect(widget.maxLines, isNull, reason: text);
        expect(widget.overflow, isNot(TextOverflow.ellipsis), reason: text);
        final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
        expect(paragraph.didExceedMaxLines, isFalse, reason: text);
      }
    });

    testWidgets('a portfolio photo reads its label and opens', (tester) async {
      var opened = 0;
      await pump(
        tester,
        SizedBox(
          width: 110,
          child: HPortfolioThumb(
            image: _photo('nicho-cabelo'),
            tag: 'Mechas',
            semanticLabel: 'Mechas cor de mel. Toque para ver e agendar',
            onPressed: () => opened++,
          ),
        ),
      );

      await tester.tap(find.byType(HPortfolioThumb));

      expect(opened, 1);
      expect(
        find.bySemanticsLabel('Mechas cor de mel. Toque para ver e agendar'),
        findsOneWidget,
      );
    });

    testWidgets('the stars and the summary read as one sentence each', (
      tester,
    ) async {
      await pump(
        tester,
        const SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HStars(rating: 4, semanticLabel: '4 de 5 estrelas'),
              HRatingSummary(
                average: '4,9',
                stars: 5,
                countLabel: '128 avaliações',
                distribution: [0.86, 0.10, 0.03, 0.01, 0],
                semanticLabel: 'Nota 4,9 de 5, com 128 avaliações',
              ),
              HRatingLine(
                rating: '4,9',
                detail: '(128 avaliações)',
                semanticLabel: 'Nota 4,9 de 5, 128 avaliações',
              ),
            ],
          ),
        ),
      );

      expect(find.bySemanticsLabel('4 de 5 estrelas'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Nota 4,9 de 5, com 128 avaliações'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('Nota 4,9 de 5, 128 avaliações'),
        findsOneWidget,
      );
    });

    testWidgets('a review shows the reply of the salon only when it has one', (
      tester,
    ) async {
      await pump(
        tester,
        const SizedBox(
          width: 350,
          child: HReviewCard(
            initials: 'CT',
            author: 'Camila T.',
            meta: '19 de out. · Progressiva',
            rating: 4,
            ratingLabel: '4 de 5 estrelas',
            text: 'Resultado ótimo.',
          ),
        ),
      );

      expect(find.text('Camila T.'), findsOneWidget);
      expect(find.textContaining('Resposta'), findsNothing);
    });

    testWidgets('an info row with a callback is a button; without, text', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HSettingsRow(
                compact: true,
                icon: HoreliaIcons.chat,
                title: 'Tirar uma dúvida pelo WhatsApp',
                subtitle: 'Para agendar, use o app.',
                external: true,
                onPressed: () => taps++,
              ),
              const HSettingsRow(
                compact: true,
                title: 'Tolerância de atraso: 15 min',
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Tirar uma dúvida pelo WhatsApp'));
      await tester.tap(find.text('Tolerância de atraso: 15 min'));

      expect(taps, 1);
      expect(find.byIcon(HoreliaIcons.external), findsOneWidget);
    });

    testWidgets('the buttons over a photo keep the 48 touch area', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HPhotoButton(
          icon: HoreliaIcons.back,
          label: 'Voltar',
          onPressed: () => taps++,
        ),
      );

      await tester.tap(find.bySemanticsLabel('Voltar'));

      expect(taps, 1);
      expect(
        tester.getSize(find.byType(HPhotoButton)),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('the photo dots show at most five and none for one photo', (
      tester,
    ) async {
      await pump(tester, const HPhotoDots(count: 12, current: 11));
      expect(
        find.descendant(
          of: find.byType(HPhotoDots),
          matching: find.byType(AnimatedContainer),
        ),
        findsNWidgets(5),
      );

      await pump(tester, const HPhotoDots(count: 1, current: 0));
      expect(
        find.descendant(
          of: find.byType(HPhotoDots),
          matching: find.byType(AnimatedContainer),
        ),
        findsNothing,
      );
    });

    testWidgets('the photo counter reads which photo it is', (tester) async {
      await pump(
        tester,
        const HPhotoCounter(label: '3/12', semanticLabel: 'Foto 3 de 12'),
      );

      expect(find.bySemanticsLabel('Foto 3 de 12'), findsOneWidget);
    });

    testWidgets('the shades and the sheet edge sit on the photo, taps go by', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        SizedBox(
          width: 390,
          height: 300,
          child: Stack(
            children: [
              Positioned.fill(child: GestureDetector(onTap: () => taps++)),
              const HPhotoScrim(height: 120),
              const HPhotoScrim(height: 190, edge: HPhotoScrimEdge.bottom),
              const HSheetEdge(overlap: 24),
            ],
          ),
        ),
      );

      final scrims = find.byType(HPhotoScrim);
      expect(tester.getSize(scrims.first).height, 120);
      expect(tester.getSize(scrims.last).height, 190);
      expect(
        tester.getBottomLeft(scrims.last).dy,
        tester.getBottomLeft(find.byType(HSheetEdge)).dy,
      );
      expect(tester.getSize(find.byType(HSheetEdge)).height, 24);

      await tester.tapAt(tester.getCenter(find.byType(HSheetEdge)));
      await tester.tapAt(tester.getTopLeft(scrims.first) + const Offset(8, 8));
      expect(taps, 2);
    });
  });
}
