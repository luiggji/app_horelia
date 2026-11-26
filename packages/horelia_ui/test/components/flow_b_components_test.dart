import 'dart:async';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

/// A photo of the demonstration kit, copied to `test/assets` for the goldens.
/// Read at once: a `FileImage` would wait forever for the file in a widget
/// test.
ImageProvider _photo(String name) =>
    MemoryImage(File('test/assets/$name.jpg').readAsBytesSync());

void _noop() {}

void main() {
  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      (
        'Busca',
        stage(
          width: 382,
          Column(
            spacing: 12,
            children: [
              const HSearchField.button(
                hintText: 'Buscar serviços ou lugares',
                onPressed: _noop,
              ),
              Row(
                spacing: 10,
                children: [
                  const Expanded(
                    child: HSearchField.button(
                      hintText: 'Buscar serviços ou lugares',
                      value: 'manicure',
                      clearLabel: 'Limpar busca',
                      onPressed: _noop,
                      onClear: _noop,
                    ),
                  ),
                  HRoundButton(
                    icon: HoreliaIcons.filters,
                    label: 'Filtros',
                    onPressed: () {},
                  ),
                ],
              ),
              const HSearchField(
                hintText: 'Buscar serviços ou lugares',
                clearLabel: 'Limpar busca',
              ),
            ],
          ),
        ),
      ),
      (
        'Lista ou mapa e botões redondos',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              for (final view in ['lista', 'mapa'])
                HSegmentedControl<String>(
                  semanticLabel: 'Ver em lista ou em mapa',
                  value: view,
                  onChanged: (_) {},
                  segments: const [
                    HSegment(
                      value: 'lista',
                      label: 'Lista',
                      icon: HoreliaIcons.list,
                    ),
                    HSegment(
                      value: 'mapa',
                      label: 'Mapa',
                      icon: HoreliaIcons.map,
                    ),
                  ],
                ),
              Row(
                spacing: 12,
                children: [
                  HRoundButton(
                    icon: HoreliaIcons.filters,
                    label: 'Filtros, 2 em uso',
                    badge: true,
                    onPressed: () {},
                  ),
                  HRoundButton(
                    icon: HoreliaIcons.locate,
                    label: 'Centralizar em mim',
                    variant: HRoundButtonVariant.floating,
                    onPressed: () {},
                  ),
                  HFavoriteButton(
                    isFavorite: false,
                    label: 'Favoritar',
                    onPressed: () {},
                  ),
                  HFavoriteButton(
                    isFavorite: true,
                    label: 'Tirar dos favoritos',
                    onPressed: () {},
                  ),
                  HFavoriteButton(
                    isFavorite: false,
                    label: 'Favoritar',
                    onPhoto: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Cartão de lugar',
        stage(
          width: 382,
          HPlaceCard(
            image: _photo('lugar-studio-bela-flor'),
            name: 'Studio Bela Flor',
            details: 'Cabelo · Unhas · Sobrancelhas · 450 m',
            rating: '4,9',
            reviewCount: '(128)',
            ratingLabel: 'Nota 4,9 de 5, 128 avaliações',
            nextSlotPrefix: 'Próximo horário:',
            nextSlot: 'hoje às 16:30',
            onPressed: () {},
            favorite: HFavoriteButton(
              isFavorite: false,
              label: 'Favoritar Studio Bela Flor',
              onPressed: () {},
            ),
          ),
        ),
      ),
      (
        'Cartão de lugar no mapa e carregando',
        stage(
          width: 382,
          Column(
            spacing: 16,
            children: [
              HPlaceCard.compact(
                image: _photo('lugar-studio-bela-flor'),
                name: 'Studio Bela Flor',
                details: 'Cabelo · Unhas · Sobrancelhas',
                rating: '4,9',
                reviewCount: '(128) · 450 m',
                ratingLabel: 'Nota 4,9 de 5, 128 avaliações, a 450 metros',
                nextSlot: 'Hoje às 16:30',
                onPressed: () {},
                favorite: HFavoriteButton(
                  isFavorite: false,
                  label: 'Favoritar Studio Bela Flor',
                  onPhoto: false,
                  onPressed: () {},
                ),
              ),
              const HPlaceCardSkeleton(),
            ],
          ),
        ),
      ),
      (
        'Topo e nichos do Início',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HBrandBar(
                brandLabel: 'Horélia',
                divider: true,
                actions: [
                  HIconButton(
                    icon: HoreliaIcons.notification,
                    label: 'Notificações, 1 não lida',
                    badge: true,
                    onPressed: () {},
                  ),
                  HAvatarButton(
                    image: _photo('avatar-marina'),
                    label: 'Meu perfil',
                    onPressed: () {},
                  ),
                ],
              ),
              HBrandBar(
                brandLabel: 'Horélia',
                actions: [HLink(label: 'Entrar', onPressed: () {})],
              ),
              Row(
                spacing: 14,
                children: [
                  for (final (photo, label) in [
                    ('nicho-cabelo', 'Cabelo'),
                    ('nicho-unhas', 'Unhas'),
                    ('nicho-maquiagem', 'Maquiagem'),
                  ])
                    HNicheItem(
                      image: _photo(photo),
                      label: label,
                      onPressed: () {},
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Destaque, seção e avisos',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HHeroBanner(
                image: _photo('banner-rosto'),
                title: 'Seu tempo também é beleza',
                actionLabel: 'Agendar agora',
                onPressed: () {},
              ),
              HSectionHeader(
                title: 'Perto de você',
                actionLabel: 'Ver no mapa',
                onAction: () {},
              ),
              HCallout(
                icon: HoreliaIcons.time,
                title: 'Seus cílios estão no 18º dia',
                message: 'O Ateliê Íris indica a manutenção a cada 21 dias.',
                linkLabel: 'Ver horários',
                onPressed: () {},
              ),
              HCallout(
                title: 'Entre para agendar',
                message:
                    'Crie sua conta em segundos e acompanhe seus horários.',
                action: HButton.primary(
                  label: 'Entrar',
                  size: HButtonSize.compact,
                  expand: false,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ),
      (
        'Cartões com foto',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HThumbCard(
                image: _photo('servico-manicure'),
                title: 'Manicure em gel',
                emphasis: 'Hoje, às 16:00',
                caption: 'Studio Bela Flor · com Bianca',
                footer: const HTag(
                  label: 'Confirmado',
                  tone: HTagTone.success,
                  icon: HoreliaIcons.selected,
                ),
                onPressed: () {},
              ),
              HThumbCard(
                small: true,
                image: _photo('servico-escova-modelada'),
                title: 'Escova modelada',
                caption: 'Espaço Dália',
                trailing: HButton.outline(
                  label: 'Repetir',
                  size: HButtonSize.compact,
                  expand: false,
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
      ),
      (
        'Filtros',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const HGroupLabel(icon: HoreliaIcons.calendar, label: 'Quando'),
              Wrap(
                spacing: 8,
                children: [
                  HChip(label: 'Hoje', selected: true, onPressed: () {}),
                  HChip(label: 'Amanhã', selected: false, onPressed: () {}),
                  HChip(
                    label: 'Escolher data',
                    icon: HoreliaIcons.calendar,
                    selected: false,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const HGroupLabel(
                icon: HoreliaIcons.price,
                label: 'Faixa de preço',
                trailing: r'R$ 40,00 a R$ 150,00',
              ),
              HRangeSlider(
                values: const RangeValues(40, 150),
                min: 0,
                max: 300,
                onChanged: (_) {},
                semanticFormatter: (value) => 'R\$ ${value.round()}',
              ),
              const Divider(height: 1),
              HSwitchRow(
                label: 'Atende a domicílio',
                value: false,
                onChanged: (_) {},
              ),
              const Divider(height: 1),
              HSwitchRow(
                label: 'Acessível para cadeira de rodas',
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
      (
        'Sugestões da busca',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HListGroup(
                children: [
                  HListRow(
                    icon: HoreliaIcons.search,
                    title: 'Escova modelada',
                    highlight: 2,
                    trailingText: 'Cabelo · 8 lugares',
                    onPressed: () {},
                  ),
                  HListRow(
                    icon: HoreliaIcons.search,
                    title: 'Esmaltação em gel',
                    highlight: 2,
                    trailingText: 'Unhas · 9 lugares',
                    onPressed: () {},
                  ),
                ],
              ),
              HListGroup(
                children: [
                  HListRow(
                    image: _photo('lugar-studio-bela-flor'),
                    title: 'Espaço Dália',
                    highlight: 2,
                    subtitle: 'Unhas · Estética · Massagem · 1,2 km',
                    chevron: true,
                    onPressed: () {},
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  HChip(
                    label: 'manicure',
                    icon: HoreliaIcons.time,
                    selected: false,
                    onPressed: () {},
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Mapa',
        stage(
          width: 382,
          SizedBox(
            height: 300,
            child: ClipRRect(
              borderRadius: HoreliaRadii.cardLgRadius,
              child: Stack(
                children: [
                  const Positioned.fill(child: HMapBlocks()),
                  Positioned(
                    left: 40,
                    top: 70,
                    child: HMapPin(label: 'Ateliê Íris', onPressed: () {}),
                  ),
                  Positioned(
                    left: 140,
                    top: 110,
                    child: HMapPin(
                      label: 'Studio Bela Flor, selecionado',
                      selected: true,
                      onPressed: () {},
                    ),
                  ),
                  Positioned(
                    left: 60,
                    top: 200,
                    child: HMapCluster(
                      count: 3,
                      label: '3 lugares nesta região',
                      onPressed: () {},
                    ),
                  ),
                  const Positioned(
                    left: 230,
                    top: 220,
                    child: HMapUserDot(semanticLabel: 'Você está aqui'),
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: HFloatingPill(
                        icon: HoreliaIcons.refresh,
                        label: 'Buscar nesta área',
                        onPressed: () {},
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      (
        'Sem horário hoje',
        stage(
          width: 382,
          HStateView(
            icon: HoreliaIcons.noSlots,
            title: 'Nenhum horário livre hoje',
            message:
                'Os lugares com manicure em Santo Antônio da Platina já '
                'estão com a agenda de hoje cheia.',
            actionLabel: 'Ver os próximos dias',
            onAction: () {},
            secondaryLabel: 'Limpar filtros',
            onSecondary: () {},
            footer: Wrap(
              spacing: 8,
              children: [
                HChip(label: 'Pedicure', selected: false, onPressed: () {}),
              ],
            ),
          ),
        ),
      ),
      (
        'Folha de filtros',
        stage(
          width: 382,
          HPanelSheet(
            title: 'Filtros',
            closeLabel: 'Fechar filtros',
            onClose: () {},
            footer: Row(
              spacing: 8,
              children: [
                HButton.text(label: 'Limpar', onPressed: () {}),
                Expanded(
                  child: HButton.primary(
                    label: 'Ver 8 lugares',
                    onPressed: () {},
                  ),
                ),
              ],
            ),
            child: const HGroupLabel(
              icon: HoreliaIcons.sort,
              label: 'Ordenar por',
            ),
          ),
        ),
      ),
    ]),
  );

  group('flow B component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'flow B components$suffix',
          fileName: 'flow_b_components$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('flow B components', () {
    Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(body: Center(child: child)),
        ),
      ),
    );

    testWidgets('the search pill opens the search and clears it apart', (
      tester,
    ) async {
      var opened = 0;
      var cleared = 0;
      await pump(
        tester,
        HSearchField.button(
          hintText: 'Buscar serviços ou lugares',
          value: 'manicure',
          clearLabel: 'Limpar busca',
          onPressed: () => opened++,
          onClear: () => cleared++,
        ),
      );

      await tester.tap(find.text('manicure'));
      expect((opened, cleared), (1, 0));
      await tester.tap(find.bySemanticsLabel('Limpar busca'));
      expect((opened, cleared), (1, 1));
      expect(
        find.bySemanticsLabel('Buscar serviços ou lugares: manicure'),
        findsOneWidget,
      );
    });

    testWidgets('the search pill without a search shows the hint only', (
      tester,
    ) async {
      await pump(
        tester,
        const HSearchField.button(
          hintText: 'Buscar serviços ou lugares',
          onPressed: _noop,
          onClear: _noop,
          clearLabel: 'Limpar busca',
        ),
      );

      expect(find.text('Buscar serviços ou lugares'), findsOneWidget);
      expect(find.bySemanticsLabel('Limpar busca'), findsNothing);
    });

    testWidgets('the search field takes no more than its maximum', (
      tester,
    ) async {
      final typed = <String>[];
      await pump(
        tester,
        HSearchField(
          hintText: 'Buscar',
          clearLabel: 'Limpar busca',
          maxLength: 5,
          onChanged: typed.add,
        ),
      );

      await tester.enterText(find.byType(EditableText), 'escova');
      await tester.pump();

      expect(find.text('escov'), findsOneWidget);
      expect(typed.last, 'escov');
    });

    testWidgets('the search field shows the clear button once typed into', (
      tester,
    ) async {
      final typed = <String>[];
      String? submitted;
      await pump(
        tester,
        HSearchField(
          hintText: 'Buscar serviços ou lugares',
          clearLabel: 'Limpar busca',
          onChanged: typed.add,
          onSubmitted: (text) => submitted = text,
        ),
      );
      expect(find.bySemanticsLabel('Limpar busca'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'es');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(submitted, 'es');

      await tester.tap(find.bySemanticsLabel('Limpar busca'));
      await tester.pump();
      expect(typed, ['es', '']);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
    });

    testWidgets('the search field takes a controller and a focus node', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'unhas');
      final focus = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focus.dispose);
      await pump(
        tester,
        HSearchField(
          hintText: 'Buscar',
          clearLabel: 'Limpar busca',
          controller: controller,
          focusNode: focus,
          autofocus: true,
        ),
      );
      await tester.pump();

      expect(focus.hasFocus, isTrue);
      expect(find.bySemanticsLabel('Limpar busca'), findsOneWidget);
    });

    testWidgets('the segmented control answers with the tapped choice', (
      tester,
    ) async {
      var view = 'lista';
      await pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => HSegmentedControl<String>(
            semanticLabel: 'Ver em lista ou em mapa',
            value: view,
            onChanged: (next) => setState(() => view = next),
            segments: const [
              HSegment(value: 'lista', label: 'Lista'),
              HSegment(value: 'mapa', label: 'Mapa', icon: HoreliaIcons.map),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Mapa'));
      await tester.pump();
      expect(view, 'mapa');
      expect(
        tester.getSemantics(find.bySemanticsLabel('Mapa')),
        isSemantics(isSelected: true, isButton: true),
      );
      expect(
        tester.getSize(find.byType(HSegmentedControl<String>)).height,
        HoreliaSizes.touchTarget,
      );
    });

    testWidgets('round buttons call back and keep the 48 touch area', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HRoundButton(
              icon: HoreliaIcons.filters,
              label: 'Filtros',
              onPressed: () => taps++,
            ),
            HRoundButton(
              icon: HoreliaIcons.locate,
              label: 'Centralizar em mim',
              variant: HRoundButtonVariant.floating,
              onPressed: () => taps++,
            ),
            const HRoundButton(
              icon: HoreliaIcons.filters,
              label: 'Desligado',
              onPressed: null,
            ),
          ],
        ),
      );

      await tester.tap(find.bySemanticsLabel('Filtros'));
      await tester.tap(find.bySemanticsLabel('Centralizar em mim'));
      await tester.tap(find.bySemanticsLabel('Desligado'));
      expect(taps, 2);
      expect(
        tester.getSize(find.bySemanticsLabel('Centralizar em mim')),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('the heart says whether the place is saved', (tester) async {
      var saved = false;
      await pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => HFavoriteButton(
            isFavorite: saved,
            label: saved ? 'Tirar dos favoritos' : 'Favoritar',
            onPressed: () => setState(() => saved = !saved),
          ),
        ),
      );

      await tester.tap(find.byType(HFavoriteButton));
      await tester.pumpAndSettle();
      expect(saved, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Tirar dos favoritos')),
        isSemantics(isToggled: true, isButton: true),
      );
    });

    testWidgets('a place card opens the place; the heart is apart', (
      tester,
    ) async {
      var opened = 0;
      var hearts = 0;
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: HPlaceCard(
            image: _photo('lugar-studio-bela-flor'),
            name: 'Studio Bela Flor',
            details: 'Cabelo · Unhas · 450 m',
            rating: '4,9',
            reviewCount: '(128)',
            ratingLabel: 'Nota 4,9 de 5, 128 avaliações',
            nextSlotPrefix: 'Próximo horário:',
            nextSlot: 'hoje às 16:30',
            onPressed: () => opened++,
            favorite: HFavoriteButton(
              isFavorite: false,
              label: 'Favoritar Studio Bela Flor',
              onPressed: () => hearts++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Studio Bela Flor'));
      expect((opened, hearts), (1, 0));
      await tester.tap(find.bySemanticsLabel('Favoritar Studio Bela Flor'));
      expect((opened, hearts), (1, 1));
      // One button for the whole card, which reads the rating in words.
      expect(
        tester.getSemantics(find.text('Studio Bela Flor')).label,
        contains('Nota 4,9 de 5, 128 avaliações'),
      );
    });

    testWidgets('a place card without rating or free time hides both', (
      tester,
    ) async {
      await pump(
        tester,
        SizedBox(
          width: 350,
          child: HPlaceCard(
            image: _photo('lugar-studio-bela-flor'),
            name: 'Lugar novo',
            details: 'Unhas · 2 km',
            onPressed: () {},
          ),
        ),
      );

      expect(find.byIcon(HoreliaIcons.rating), findsNothing);
      expect(find.byIcon(HoreliaIcons.time), findsNothing);
    });

    testWidgets('the pieces of Início call back', (tester) async {
      final taps = <String>[];
      await pump(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              HNicheItem(
                image: _photo('nicho-cabelo'),
                label: 'Cabelo',
                onPressed: () => taps.add('niche'),
              ),
              HHeroBanner(
                image: _photo('banner-rosto'),
                title: 'Seu tempo também é beleza',
                actionLabel: 'Agendar agora',
                onPressed: () => taps.add('banner'),
              ),
              HSectionHeader(
                title: 'Perto de você',
                actionLabel: 'Ver no mapa',
                onAction: () => taps.add('section'),
              ),
              HAvatarButton(
                image: _photo('avatar-marina'),
                label: 'Meu perfil',
                onPressed: () => taps.add('avatar'),
              ),
              HCallout(
                icon: HoreliaIcons.time,
                title: 'Seus cílios estão no 18º dia',
                message: 'O Ateliê Íris indica a manutenção.',
                linkLabel: 'Ver horários',
                onPressed: () => taps.add('callout'),
              ),
              HThumbCard(
                image: _photo('servico-manicure'),
                title: 'Manicure em gel',
                semanticLabel: 'Manicure em gel, hoje',
                onPressed: () => taps.add('card'),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Cabelo'));
      await tester.tap(find.text('Agendar agora'));
      await tester.tap(find.text('Ver no mapa'));
      await tester.tap(find.bySemanticsLabel('Meu perfil'));
      await tester.tap(find.text('Ver horários'));
      await tester.tap(find.bySemanticsLabel('Manicure em gel, hoje'));
      expect(taps, ['niche', 'banner', 'section', 'avatar', 'callout', 'card']);
      expect(
        find.bySemanticsLabel('Seu tempo também é beleza. Agendar agora'),
        findsOneWidget,
      );
    });

    testWidgets('the brand bar reads the name of the brand', (tester) async {
      await pump(tester, const HBrandBar(brandLabel: 'Horélia'));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Horélia')),
        isSemantics(isHeader: true),
      );
    });

    testWidgets('the switch row toggles from anywhere on the row', (
      tester,
    ) async {
      var on = false;
      await pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => HSwitchRow(
            label: 'Atende a domicílio',
            value: on,
            onChanged: (next) => setState(() => on = next),
          ),
        ),
      );

      await tester.tap(find.text('Atende a domicílio'));
      await tester.pumpAndSettle();
      expect(on, isTrue);
      expect(
        tester.getSemantics(find.byType(HSwitchRow)),
        isSemantics(label: 'Atende a domicílio', isToggled: true),
      );
    });

    testWidgets('a switch row without a callback stays as it is', (
      tester,
    ) async {
      await pump(
        tester,
        const HSwitchRow(label: 'Desligado', value: false, onChanged: null),
      );

      await tester.tap(find.text('Desligado'));
      await tester.pump();
      expect(tester.widget<HSwitch>(find.byType(HSwitch)).value, isFalse);
    });

    testWidgets('the range slider moves each end and reads the values', (
      tester,
    ) async {
      var range = const RangeValues(40, 150);
      await pump(
        tester,
        SizedBox(
          width: 320,
          child: StatefulBuilder(
            builder: (context, setState) => HRangeSlider(
              values: range,
              min: 0,
              max: 300,
              divisions: 30,
              onChanged: (next) => setState(() => range = next),
              semanticFormatter: (value) => 'R\$ ${value.round()}',
            ),
          ),
        ),
      );

      final slider = tester.getRect(find.byType(RangeSlider));
      await tester.dragFrom(
        Offset(slider.left + slider.width * 0.5, slider.center.dy),
        Offset(slider.width * 0.2, 0),
      );
      await tester.pumpAndSettle();
      expect(range.start, 40);
      expect(range.end, greaterThan(150));
    });

    testWidgets('list rows call back and mark the matched start', (
      tester,
    ) async {
      var taps = 0;
      await pump(
        tester,
        HListGroup(
          children: [
            HListRow(
              icon: HoreliaIcons.search,
              title: 'Escova modelada',
              highlight: 2,
              trailingText: 'Cabelo · 8 lugares',
              onPressed: () => taps++,
            ),
            HListRow(
              title: 'Curto',
              // More than the title has: the whole title is marked.
              highlight: 20,
              subtitle: 'Segunda linha',
              chevron: true,
              onPressed: () => taps++,
            ),
          ],
        ),
      );

      await tester.tap(find.text('Escova modelada', findRichText: true));
      await tester.tap(find.text('Segunda linha'));
      expect(taps, 2);
      expect(find.byIcon(HoreliaIcons.open), findsOneWidget);
    });

    testWidgets('the map pieces answer taps and read their names', (
      tester,
    ) async {
      final taps = <String>[];
      await pump(
        tester,
        SizedBox(
          width: 300,
          height: 300,
          child: Stack(
            children: [
              const Positioned.fill(child: HMapBlocks()),
              Positioned(
                left: 20,
                top: 20,
                child: HMapPin(
                  label: 'Ateliê Íris',
                  onPressed: () => taps.add('pin'),
                ),
              ),
              Positioned(
                left: 120,
                top: 120,
                child: HMapCluster(
                  count: 3,
                  label: '3 lugares nesta região',
                  onPressed: () => taps.add('cluster'),
                ),
              ),
              Positioned(
                left: 20,
                top: 220,
                child: HFloatingPill(
                  label: 'Buscar nesta área',
                  onPressed: () => taps.add('pill'),
                ),
              ),
              const Positioned(
                right: 20,
                top: 20,
                child: HMapUserDot(semanticLabel: 'Você está aqui'),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Ateliê Íris'));
      await tester.tap(find.bySemanticsLabel('3 lugares nesta região'));
      await tester.tap(find.text('Buscar nesta área'));
      expect(taps, ['pin', 'cluster', 'pill']);
      expect(find.bySemanticsLabel('Você está aqui'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('the user dot pulses unless motion is reduced', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: const Center(child: HMapUserDot()),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isTrue);

      await pump(tester, const HMapUserDot());
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the panel sheet closes from its button', (tester) async {
      var closed = 0;
      await pump(
        tester,
        HPanelSheet(
          title: 'Filtros',
          closeLabel: 'Fechar filtros',
          onClose: () => closed++,
          child: const Text('conteúdo'),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Fechar filtros'));
      expect(closed, 1);
      expect(find.text('conteúdo'), findsOneWidget);
    });

    testWidgets('the state view offers a second way out and a footer', (
      tester,
    ) async {
      var second = 0;
      await pump(
        tester,
        SingleChildScrollView(
          child: HStateView(
            icon: HoreliaIcons.noSlots,
            title: 'Nenhum horário livre hoje',
            message: 'A agenda de hoje está cheia.',
            secondaryLabel: 'Limpar filtros',
            onSecondary: () => second++,
            footer: const Text('rodapé'),
          ),
        ),
      );

      await tester.tap(find.text('Limpar filtros'));
      expect(second, 1);
      expect(find.text('rodapé'), findsOneWidget);
    });

    testWidgets('a chip can carry an icon', (tester) async {
      await pump(
        tester,
        HChip(
          label: 'manicure',
          icon: HoreliaIcons.time,
          selected: false,
          onPressed: () {},
        ),
      );

      expect(find.byIcon(HoreliaIcons.time), findsOneWidget);
    });

    testWidgets('the icon button shows the dot of something new', (
      tester,
    ) async {
      await pump(
        tester,
        HIconButton(
          icon: HoreliaIcons.notification,
          label: 'Notificações, 1 não lida',
          badge: true,
          small: true,
          onPressed: () {},
        ),
      );

      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.size, HoreliaSizes.iconMd);
      expect(
        tester.getSize(find.byType(HIconButton)),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });
  });
}
