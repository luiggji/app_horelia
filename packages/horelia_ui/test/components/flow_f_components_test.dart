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
        'Linhas de configuração',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HListGroup(
                children: [
                  const HSettingsRow(
                    icon: HoreliaIcons.profile,
                    title: 'Meus dados',
                    onPressed: _noop,
                  ),
                  const HSettingsRow(
                    icon: HoreliaIcons.place,
                    title: 'Como chegar',
                    external: true,
                    onPressed: _noop,
                  ),
                  const HSettingsRow(
                    icon: HoreliaIcons.info,
                    title: 'Sobre a Horélia',
                    trailingText: 'Versão 1.0',
                  ),
                  HSettingsRow(
                    leading: Image.asset(
                      'assets/brand/google_g.png',
                      package: 'horelia_ui',
                      width: 20,
                      height: 20,
                    ),
                    title: 'Google',
                    trailing: const HTag(
                      label: 'Ligado',
                      tone: HTagTone.success,
                    ),
                  ),
                ],
              ),
              HListGroup(
                children: [
                  const HSettingsRow(
                    title: 'Confirmações e lembretes',
                    subtitle: 'Sempre ligados: fazem parte do agendamento',
                    locked: true,
                  ),
                  const HSettingsRow(
                    title: 'Localização',
                    subtitle: 'Só enquanto você usa o app',
                    onPressed: _noop,
                  ),
                  HSettingsRow.toggle(
                    title: 'Vagas da lista de espera',
                    subtitle: 'Quando abrir um horário que serve para você',
                    value: true,
                    onChanged: (_) {},
                  ),
                  HSettingsRow.toggle(
                    title: 'E-mail',
                    value: false,
                    onChanged: (_) {},
                  ),
                  const HSettingsRow(
                    title: 'Excluir minha conta',
                    subtitle: 'Apaga os seus dados da Horélia',
                    danger: true,
                    onPressed: _noop,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      (
        'Notificações',
        stage(
          width: 382,
          const HListGroup(
            children: [
              HNotificationRow(
                icon: HoreliaIcons.success,
                title: 'Horário confirmado',
                message:
                    'Manicure em gel, sexta-feira, 13 de novembro, às 15:00 · '
                    'Studio Bela Flor.',
                time: 'Há 10 min',
                unread: true,
                unreadLabel: 'Não lida',
                onPressed: _noop,
              ),
              HNotificationRow(
                icon: HoreliaIcons.waitlist,
                title: 'Abriu uma vaga',
                message:
                    'Abriu uma vaga: sábado, às 10:00 · Espaço Dália. Quem '
                    'confirmar primeiro fica com ela.',
                time: 'Há 1 h',
                unread: true,
                unreadLabel: 'Não lida',
                actionLabel: 'Quero a vaga',
                onAction: _noop,
              ),
              HNotificationRow(
                icon: HoreliaIcons.review,
                title: 'Como foi?',
                message: 'Conte como foi: manicure · Studio Bela Flor.',
                time: 'Terça, 18:30',
                onPressed: _noop,
              ),
            ],
          ),
        ),
      ),
      (
        'Perfil',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HProfileCard(
                image: _photo('avatar-marina'),
                name: 'Marina Souza',
                detail: 'marina@email.com',
                onPressed: () {},
              ),
              const HProfileCard(
                name: 'Maria Eduarda de Albuquerque Sampaio',
                detail: 'maria.eduarda.albuquerque@email.com.br',
                onPressed: _noop,
              ),
              const HPromoCard(
                title: 'Tem um salão ou atende por conta?',
                message: 'Conheça a Horélia Negócios',
                onPressed: _noop,
              ),
            ],
          ),
        ),
      ),
      (
        'Lugar salvo',
        stage(
          width: 382,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HPlaceCard.row(
                image: _photo('lugar-studio-bela-flor'),
                name: 'Studio Bela Flor',
                details: 'Cabelo · Unhas · Sobrancelhas',
                rating: '4,9',
                reviewCount: '(128) · 450 m',
                ratingLabel: 'Nota 4,9 de 5, 128 avaliações, 450 m',
                nextSlot: 'Hoje às 16:30',
                favorite: const HFavoriteButton(
                  isFavorite: true,
                  onPhoto: false,
                  label: 'Tirar Studio Bela Flor dos favoritos',
                  onPressed: _noop,
                ),
                onPressed: () {},
              ),
              HPlaceCard.row(
                image: _photo('lugar-studio-bela-flor'),
                name: 'Ateliê Íris',
                details: 'Sobrancelhas · Cílios · Maquiagem',
                rating: '4,7',
                reviewCount: '(42) · 2,3 km',
                nextSlot: 'Amanhã às 09:00',
                nextSlotToday: false,
                favorite: const HFavoriteButton(
                  isFavorite: true,
                  onPhoto: false,
                  label: 'Tirar Ateliê Íris dos favoritos',
                  onPressed: _noop,
                ),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
      (
        'Avisos dentro da tela',
        stage(
          width: 382,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HAlert(
                icon: HoreliaIcons.privacy,
                message:
                    'A Horélia guarda o seu nome, o seu celular e o seu '
                    'e-mail para o salão atender você.',
                closing: 'Não vendemos nem repassamos esses dados.',
              ),
              HAlert(
                tone: HAlertTone.success,
                lead: 'Presença confirmada.',
                message: 'O salão já sabe que você vem.',
              ),
              HAlert(
                tone: HAlertTone.warning,
                lead: 'O salão pede 24 h de antecedência.',
                message: 'Se der, prefira remarcar.',
              ),
              HAlert(
                tone: HAlertTone.error,
                lead: 'Não deu para confirmar o horário.',
                message: 'Nada foi marcado no seu nome. Tente de novo.',
              ),
            ],
          ),
        ),
      ),
      (
        'Aviso rápido',
        stage(
          width: 382,
          const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              HToastBar(
                message: 'Tirado dos seus favoritos',
                actionLabel: 'Desfazer',
                onAction: _noop,
              ),
              HToastBar(message: 'Dados salvos'),
            ],
          ),
        ),
      ),
    ]),
  );

  group('flow F component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'flow F components$suffix',
          fileName: 'flow_f_components$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('flow F components', () {
    Widget app(Widget child) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        theme: HoreliaTheme.light(),
        home: Scaffold(
          body: Center(child: SizedBox(width: 350, child: child)),
        ),
      ),
    );

    testWidgets('a settings row opens on a tap anywhere on it', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          HSettingsRow(
            icon: HoreliaIcons.profile,
            title: 'Meus dados',
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tapAt(
        tester.getTopLeft(find.byType(HSettingsRow)) + const Offset(4, 4),
      );

      expect(taps, 1);
      expect(find.byIcon(HoreliaIcons.open), findsOneWidget);
      expect(
        tester.getSize(find.byType(HSettingsRow)).height,
        HoreliaSizes.listRow,
      );
      expect(
        tester.getSemantics(find.byType(HSettingsRow)),
        isSemantics(label: 'Meus dados', isButton: true, hasTapAction: true),
      );
    });

    testWidgets('a settings row marks what leaves the app and what is fixed', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HSettingsRow(
                icon: HoreliaIcons.place,
                title: 'Como chegar',
                external: true,
                onPressed: _noop,
              ),
              HSettingsRow(
                title: 'Confirmações e lembretes',
                subtitle: 'Sempre ligados',
                locked: true,
              ),
              HSettingsRow(
                icon: HoreliaIcons.info,
                title: 'Sobre a Horélia',
                trailingText: 'Versão 1.0',
              ),
            ],
          ),
        ),
      );

      expect(find.byIcon(HoreliaIcons.external), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.locked), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.open), findsNothing);
      expect(
        tester.getSemantics(find.text('Confirmações e lembretes')),
        isSemantics(label: 'Confirmações e lembretes\nSempre ligados'),
      );
      expect(
        tester.getSemantics(find.text('Sobre a Horélia')),
        isSemantics(label: 'Sobre a Horélia\nVersão 1.0'),
      );
    });

    testWidgets('a settings row with a switch toggles and reads its state', (
      tester,
    ) async {
      var value = false;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => HSettingsRow.toggle(
              title: 'Novidades e ofertas',
              subtitle: 'Só enviamos se você deixar',
              value: value,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.byType(HSettingsRow)),
        isSemantics(
          label: 'Novidades e ofertas\nSó enviamos se você deixar',
          hasToggledState: true,
          isToggled: false,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.text('Novidades e ofertas'));
      await tester.pump();

      expect(value, isTrue);
      expect(tester.widget<HSwitch>(find.byType(HSwitch)).value, isTrue);
    });

    testWidgets('a settings row with a switch and no callback stays put', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HSettingsRow.toggle(
            title: 'WhatsApp',
            value: true,
            onChanged: null,
          ),
        ),
      );

      await tester.tap(find.text('WhatsApp'));
      await tester.pump();

      expect(tester.widget<HSwitch>(find.byType(HSwitch)).value, isTrue);
    });

    testWidgets('a notification opens its subject and says it is unread', (
      tester,
    ) async {
      var opened = 0;
      await tester.pumpWidget(
        app(
          HNotificationRow(
            icon: HoreliaIcons.success,
            title: 'Horário confirmado',
            message: 'Manicure em gel, sexta, às 15:00 · Studio Bela Flor.',
            time: 'Há 10 min',
            unread: true,
            unreadLabel: 'Não lida',
            onPressed: () => opened++,
          ),
        ),
      );

      await tester.tap(find.text('Horário confirmado'));

      expect(opened, 1);
      expect(
        tester.getSemantics(find.byType(HNotificationRow)),
        isSemantics(
          label:
              'Horário confirmado\n'
              'Manicure em gel, sexta, às 15:00 · Studio Bela Flor.\n'
              'Há 10 min\nNão lida',
          isButton: true,
          hasTapAction: true,
        ),
      );
    });

    testWidgets('a notification with an answer only answers on its button', (
      tester,
    ) async {
      var opened = 0;
      var answered = 0;
      await tester.pumpWidget(
        app(
          HNotificationRow(
            icon: HoreliaIcons.waitlist,
            title: 'Abriu uma vaga',
            message: 'Abriu uma vaga: sábado, às 10:00 · Espaço Dália.',
            time: 'Há 1 h',
            actionLabel: 'Quero a vaga',
            onPressed: () => opened++,
            onAction: () => answered++,
          ),
        ),
      );

      await tester.tap(find.text('Abriu uma vaga'));
      await tester.tap(find.text('Quero a vaga'));

      expect(opened, 0);
      expect(answered, 1);
      expect(
        tester.getSize(find.byType(HButton)).height,
        HoreliaSizes.touchTarget,
      );
    });

    testWidgets('a read notification without a subject only informs', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HNotificationRow(
            icon: HoreliaIcons.time,
            title: 'Hora de cuidar dos cílios',
            message: 'Faz 18 dias.',
            time: 'Domingo, 10:00',
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(HNotificationRow)),
        isSemantics(
          label: 'Hora de cuidar dos cílios\nFaz 18 dias.\nDomingo, 10:00',
        ),
      );
    });

    testWidgets('the profile card opens the account, with or without photo', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          HProfileCard(
            name: 'Marina Souza',
            detail: 'marina@email.com',
            semanticLabel: 'Meus dados, Marina Souza',
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.text('Marina Souza'));

      expect(taps, 1);
      expect(find.byIcon(HoreliaIcons.profile), findsOneWidget);
      expect(find.bySemanticsLabel('Meus dados, Marina Souza'), findsOneWidget);
    });

    testWidgets('the promo card calls back', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          HPromoCard(
            title: 'Tem um salão ou atende por conta?',
            message: 'Conheça a Horélia Negócios',
            onPressed: () => taps++,
          ),
        ),
      );

      await tester.tap(find.byType(HPromoCard));

      expect(taps, 1);
    });

    testWidgets('a saved place opens the place; the heart is apart', (
      tester,
    ) async {
      var opened = 0;
      var hearts = 0;
      await tester.pumpWidget(
        app(
          HPlaceCard.row(
            image: _photo('lugar-studio-bela-flor'),
            name: 'Studio Bela Flor',
            details: 'Cabelo · Unhas',
            nextSlot: 'Amanhã às 09:00',
            nextSlotToday: false,
            favorite: HFavoriteButton(
              isFavorite: true,
              onPhoto: false,
              label: 'Tirar Studio Bela Flor dos favoritos',
              onPressed: () => hearts++,
            ),
            onPressed: () => opened++,
          ),
        ),
      );

      await tester.tap(find.text('Studio Bela Flor'));
      await tester.tap(
        find.bySemanticsLabel('Tirar Studio Bela Flor dos favoritos'),
      );

      expect(opened, 1);
      expect(hearts, 1);
      final slot = tester.widget<Icon>(find.byIcon(HoreliaIcons.time));
      expect(slot.color, HoreliaColors.light.muted);
    });

    testWidgets('an alert reads at once when it answers an action', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HAlert(
            tone: HAlertTone.success,
            lead: 'Presença confirmada.',
            message: 'O salão já sabe que você vem.',
            announce: true,
          ),
        ),
      );

      expect(
        tester.getSemantics(find.byType(HAlert)),
        isSemantics(
          label: 'Presença confirmada. O salão já sabe que você vem.',
          isLiveRegion: true,
        ),
      );
      expect(find.byIcon(HoreliaIcons.success), findsOneWidget);
    });

    testWidgets('each tone of alert has its own icon', (tester) async {
      await tester.pumpWidget(
        app(
          const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              HAlert(message: 'Informação.'),
              HAlert(tone: HAlertTone.warning, message: 'Atenção.'),
              HAlert(tone: HAlertTone.error, message: 'Erro.'),
            ],
          ),
        ),
      );

      expect(find.byIcon(HoreliaIcons.info), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.warning), findsOneWidget);
      expect(find.byIcon(HoreliaIcons.error), findsOneWidget);
    });

    testWidgets('the quick notice shows, undoes and leaves on its own', (
      tester,
    ) async {
      var undone = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(
            body: Builder(
              builder: (context) => Center(
                child: TextButton(
                  onPressed: () => HToast.show(
                    context,
                    message: 'Tirado dos seus favoritos',
                    actionLabel: 'Desfazer',
                    onAction: () => undone++,
                  ),
                  child: const Text('Tirar'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tirar'));
      await tester.pumpAndSettle();
      expect(find.text('Tirado dos seus favoritos'), findsOneWidget);

      await tester.tap(find.text('Desfazer'));
      await tester.pumpAndSettle();
      expect(undone, 1);
      expect(find.text('Tirado dos seus favoritos'), findsNothing);

      // Without the action, it leaves after its 4 seconds.
      await tester.tap(find.text('Tirar'));
      await tester.pumpAndSettle();
      expect(find.byType(HToastBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(HToastBar), findsNothing);
      expect(undone, 1);
    });

    testWidgets('a quick notice without a way back is only the sentence', (
      tester,
    ) async {
      await tester.pumpWidget(app(const HToastBar(message: 'Dados salvos')));

      expect(find.text('Dados salvos'), findsOneWidget);
      expect(find.byType(HPressable), findsNothing);
    });

    testWidgets('the name of the brand and the sign-in marks are pictures', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HBrandWordmark(height: 28),
              HSocialMark(provider: HSocialProvider.google),
              HSocialMark(provider: HSocialProvider.apple, size: 24),
            ],
          ),
        ),
      );

      expect(tester.getSize(find.byType(HBrandWordmark)).height, 28);
      expect(
        tester.getSize(find.byType(HSocialMark).first),
        const Size.square(HoreliaSizes.iconMd),
      );
      expect(
        tester.getSize(find.byType(HSocialMark).last),
        const Size.square(24),
      );
      // Decorative: the text beside them says what they are.
      expect(
        tester.getSemantics(find.byType(Row)).getSemanticsData().label,
        isEmpty,
      );
    });
  });
}
