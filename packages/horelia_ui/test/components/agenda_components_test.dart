import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

const Color _salon = Color(0xFF4F7A5B);

void main() {
  void noop() {}

  HAgendaEntry entry(
    HAgendaEntryKind kind,
    String title, {
    String? detail,
    List<HAgendaMark> marks = const [],
    HAgendaAttendance attendance = HAgendaAttendance.none,
    bool selected = false,
  }) => HAgendaEntry(
    kind: kind,
    title: title,
    detail: detail,
    marks: marks,
    attendance: attendance,
    salonColor: _salon,
    selected: selected,
    onPressed: kind == HAgendaEntryKind.buffer ? null : noop,
    semanticLabel: title,
  );

  Widget sized(Widget child, {double height = 64, double width = 208}) => stage(
    SizedBox(height: height, child: child),
    width: width,
  );

  List<(String, Widget)> entries() => [
    (
      'Marcado',
      sized(
        entry(
          HAgendaEntryKind.booked,
          'Maria Souza',
          detail: '15:00 · Escova modelada',
          attendance: HAgendaAttendance.confirmed,
        ),
      ),
    ),
    (
      'Sem resposta',
      sized(
        entry(
          HAgendaEntryKind.booked,
          'Beatriz Costa',
          detail: '17:00 · Escova',
          attendance: HAgendaAttendance.noAnswer,
        ),
      ),
    ),
    (
      'Já atendido',
      sized(
        entry(
          HAgendaEntryKind.attended,
          'Fernanda Lima',
          detail: '09:00 · Escova',
        ),
      ),
    ),
    (
      'Sem fechar',
      sized(
        entry(
          HAgendaEntryKind.unclosed,
          'Paula Ramos',
          detail: '10:00 · Coloração',
          marks: const [HAgendaMark('Sem fechar', attention: true)],
        ),
        height: 96,
      ),
    ),
    (
      'Faltou (curto)',
      sized(
        entry(
          HAgendaEntryKind.noShow,
          'Renata Alves',
          detail: '10:00 · Corte',
          marks: const [HAgendaMark('Faltou')],
        ),
      ),
    ),
    (
      'Cancelado',
      sized(
        entry(
          HAgendaEntryKind.cancelled,
          'Júlia Prado',
          marks: const [HAgendaMark('Cancelou fora do prazo')],
        ),
        height: 80,
      ),
    ),
    ('Limpeza', sized(entry(HAgendaEntryKind.buffer, 'Limpeza'), height: 14)),
    (
      'Bloqueado',
      sized(
        entry(
          HAgendaEntryKind.block,
          'Bloqueado',
          detail: '12:00 · Curso on-line',
        ),
      ),
    ),
    (
      'Folga',
      sized(
        entry(HAgendaEntryKind.timeOff, 'Férias', detail: '13:00 às 15:00'),
      ),
    ),
    (
      'Ocupado em outro lugar',
      sized(
        entry(
          HAgendaEntryKind.busyElsewhere,
          'Ocupado',
          detail: '11:00 · em outro lugar',
        ),
        height: 96,
      ),
    ),
    (
      'Escolhido',
      sized(
        entry(
          HAgendaEntryKind.booked,
          'Maria Souza',
          detail: '15:45 · Manicure em gel',
          attendance: HAgendaAttendance.confirmed,
          selected: true,
        ),
      ),
    ),
    (
      'Nome longo, sem reticências',
      sized(
        entry(
          HAgendaEntryKind.booked,
          'Maria Aparecida dos Santos Albuquerque',
          detail: '09:30 · Design de sobrancelhas com henna',
          marks: const [HAgendaMark('Fora da jornada', attention: true)],
        ),
        height: 80,
      ),
    ),
  ];

  List<(String, Widget)> weekCells() => [
    (
      'Dia de trabalho',
      _cell(
        lines: const [
          HAgendaWeekLine(time: '09:00', name: 'Fernanda L.'),
          HAgendaWeekLine(time: '10:00', name: 'Paula R.'),
          HAgendaWeekLine(time: '13:00', name: 'Camila R.'),
          HAgendaWeekLine(time: '15:00', name: 'Maria S.'),
          HAgendaWeekLine(time: '17:00', name: 'Beatriz C.'),
        ],
        occupancy: 6 / 9,
        occupancyLabel: '6 de 9 h ocupadas',
      ),
    ),
    (
      'Passado, com sem fechar',
      _cell(
        variant: HAgendaWeekCellVariant.past,
        lines: const [
          HAgendaWeekLine(time: '09:00', name: 'Ana C.'),
          HAgendaWeekLine(
            time: '17:00',
            name: 'Tatiane S.',
            kind: HAgendaWeekLineKind.unclosed,
          ),
          HAgendaWeekLine(
            time: '18:00',
            name: 'Ocupado',
            kind: HAgendaWeekLineKind.busy,
          ),
        ],
        occupancy: 6 / 9,
        occupancyLabel: '6 de 9 h ocupadas',
      ),
    ),
    (
      'Fechado',
      _cell(variant: HAgendaWeekCellVariant.closed, closedLabel: 'Fechado'),
    ),
    (
      'Folga',
      _cell(variant: HAgendaWeekCellVariant.closed, closedLabel: 'Folga'),
    ),
    (
      'Cabeçalho de hoje',
      stage(
        const HAgendaDayHeader(
          weekday: 'SEX',
          day: '27',
          today: true,
          semanticLabel: 'Sexta, 27, hoje',
        ),
        width: 150,
      ),
    ),
  ];

  Widget timeline() => SizedBox(
    width: 720,
    height: 420,
    child: HAgendaTimeline(
      endMinute: 14 * 60,
      hourLabel: (hour) => '${hour.toString().padLeft(2, '0')}:00',
      nowMinute: 12 * 60 + 20,
      nowLabel: '12:20',
      columns: [
        HAgendaColumn(
          name: 'Ana Paula',
          caption: '3 horários',
          initials: 'AP',
          ringColor: _salon,
          slots: [
            HAgendaSlot(
              startMinute: 9 * 60,
              endMinute: 10 * 60,
              child: entry(
                HAgendaEntryKind.attended,
                'Fernanda Lima',
                detail: '09:00 · Escova',
              ),
            ),
            HAgendaSlot(
              startMinute: 10 * 60,
              endMinute: 11 * 60 + 30,
              child: entry(
                HAgendaEntryKind.unclosed,
                'Paula Ramos',
                detail: '10:00 · Coloração',
                marks: const [HAgendaMark('Sem fechar', attention: true)],
              ),
            ),
            HAgendaSlot(
              startMinute: 11 * 60 + 30,
              endMinute: 11 * 60 + 45,
              child: entry(HAgendaEntryKind.buffer, 'Limpeza'),
            ),
            HAgendaSlot(
              startMinute: 12 * 60,
              endMinute: 13 * 60,
              child: entry(
                HAgendaEntryKind.block,
                'Bloqueado',
                detail: '12:00 · Curso on-line',
              ),
            ),
          ],
        ),
        HAgendaColumn(
          name: 'Carla',
          caption: '1 horário',
          initials: 'CA',
          ringColor: _salon,
          slots: [
            HAgendaSlot(
              startMinute: 11 * 60,
              endMinute: 12 * 60 + 30,
              child: entry(
                HAgendaEntryKind.busyElsewhere,
                'Ocupado',
                detail: '11:00 · em outro lugar',
              ),
            ),
          ],
        ),
        const HAgendaColumn(
          name: 'Juliana',
          caption: 'Folga hoje',
          initials: 'JU',
          ringColor: _salon,
          dayOffLabel: 'Folga · dia todo',
        ),
      ],
    ),
  );

  Widget panel({required bool wide}) => SizedBox(
    width: wide ? HAgendaScale.panelWidth : HoreliaSizes.screenWidth,
    height: wide ? 480 : null,
    child: HSidePanel(
      title: 'Detalhe do horário',
      closeLabel: 'Fechar o detalhe',
      onClose: noop,
      wide: wide,
      footer: HButton.outline(
        label: 'Cancelar horário',
        onPressed: noop,
        danger: true,
      ),
      child: Text(
        'Maria Souza · 15:00 às 16:30',
        style: HoreliaTextStyles.bodyLg,
      ),
    ),
  );

  group('agenda component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'agenda entries$suffix',
          fileName: 'agenda_entries$suffix',
          builder: () => GoldenTestGroup(
            columns: 4,
            children: scenarios(scale, entries()),
          ),
        ),
      );
      unawaited(
        goldenTest(
          'agenda week cells$suffix',
          fileName: 'agenda_week_cells$suffix',
          builder: () => GoldenTestGroup(
            columns: 5,
            children: scenarios(scale, weekCells()),
          ),
        ),
      );
      unawaited(
        goldenTest(
          'agenda timeline$suffix',
          fileName: 'agenda_timeline$suffix',
          builder: () => GoldenTestGroup(
            children: scenarios(scale, [('Dia por profissional', timeline())]),
          ),
        ),
      );
      unawaited(
        goldenTest(
          'side panel$suffix',
          fileName: 'side_panel$suffix',
          builder: () => GoldenTestGroup(
            columns: 2,
            children: scenarios(scale, [
              ('Tela larga', panel(wide: true)),
              ('Celular', panel(wide: false)),
            ]),
          ),
        ),
      );
    }
  });

  group('HAgendaEntry', () {
    Widget host(Widget child, {double height = 64, double scale = 1}) =>
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Center(
              child: SizedBox(width: 200, height: height, child: child),
            ),
          ),
        );

    testWidgets('a short piece with a mark shows the mark in place of the '
        'detail', (tester) async {
      await tester.pumpWidget(
        host(
          entry(
            HAgendaEntryKind.noShow,
            'Renata Alves',
            detail: '10:00 · Corte',
            marks: const [HAgendaMark('Faltou')],
          ),
        ),
      );
      final column = tester.renderObject<RenderHFitColumn>(
        find.byType(HFitColumn),
      );
      expect(column.visibleCount, 2);
      expect(find.text('Faltou'), findsOneWidget);
    });

    testWidgets('a tall piece shows the name, the detail and the mark', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          entry(
            HAgendaEntryKind.unclosed,
            'Paula Ramos',
            detail: '10:00 · Coloração',
            marks: const [HAgendaMark('Sem fechar', attention: true)],
          ),
          height: 110,
        ),
      );
      final column = tester.renderObject<RenderHFitColumn>(
        find.byType(HFitColumn),
      );
      expect(column.visibleCount, 3);
    });

    testWidgets('with large text the lines that do not fit leave whole and '
        'the name stays, never with an ellipsis', (tester) async {
      await tester.pumpWidget(
        host(
          entry(
            HAgendaEntryKind.booked,
            'Maria Aparecida dos Santos',
            detail: '09:30 · Design de sobrancelhas',
          ),
          scale: 2,
        ),
      );
      final column = tester.renderObject<RenderHFitColumn>(
        find.byType(HFitColumn),
      );
      expect(column.visibleCount, 1);
      for (final text in tester.widgetList<Text>(find.byType(Text))) {
        expect(text.overflow, isNot(TextOverflow.ellipsis));
        expect(text.maxLines, isNull);
      }
    });

    testWidgets('reads the whole piece, even what was left out', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const HAgendaEntry(
            kind: HAgendaEntryKind.booked,
            title: 'Maria Souza',
            detail: '15:00 · Escova modelada',
            semanticLabel:
                '15:00 a 15:45, Maria Souza, escova modelada com Ana Paula, '
                'presença confirmada',
            onPressed: _noop,
          ),
          height: 30,
        ),
      );
      expect(
        tester.getSemantics(find.byType(HAgendaEntry)),
        matchesSemantics(
          label:
              '15:00 a 15:45, Maria Souza, escova modelada com Ana Paula, '
              'presença confirmada',
          isButton: true,
          hasTapAction: true,
          hasSelectedState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('opens with a tap and with Enter from the keyboard', (
      tester,
    ) async {
      var opened = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        host(
          HAgendaEntry(
            kind: HAgendaEntryKind.booked,
            title: 'Maria Souza',
            semanticLabel: 'Maria Souza',
            focusNode: focus,
            onPressed: () => opened++,
          ),
        ),
      );
      await tester.tap(find.byType(HAgendaEntry));
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(opened, 2);
    });

    testWidgets('cleaning and busy elsewhere cannot be tapped', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        host(
          const HAgendaEntry(
            kind: HAgendaEntryKind.busyElsewhere,
            title: 'Ocupado',
            semanticLabel: '11:00 a 12:30, ocupado em outro lugar',
          ),
        ),
      );
      final data = tester.getSemantics(find.byType(HAgendaEntry));
      expect(data.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('in the list it is at least 56 high', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: const Center(
            child: SizedBox(
              width: 300,
              child: HAgendaEntry(
                kind: HAgendaEntryKind.block,
                title: 'Bloqueado',
                semanticLabel: 'Bloqueado',
                inList: true,
              ),
            ),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(HAgendaEntry)).height,
        greaterThanOrEqualTo(HAgendaScale.listEntryMinHeight),
      );
    });
  });

  group('HAgendaWeekCell', () {
    const lines = [
      HAgendaWeekLine(time: '09:00', name: 'Fernanda L.'),
      HAgendaWeekLine(time: '10:00', name: 'Paula R.'),
      HAgendaWeekLine(time: '13:00', name: 'Camila R.'),
      HAgendaWeekLine(time: '15:00', name: 'Maria S.'),
      HAgendaWeekLine(time: '17:00', name: 'Beatriz C.'),
    ];

    Widget host(Widget child, {double scale = 1}) => MaterialApp(
      theme: HoreliaTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Center(
          child: SizedBox(
            width: 150,
            height: HAgendaScale.weekRowHeight,
            child: child,
          ),
        ),
      ),
    );

    testWidgets('lists up to three and counts the rest', (tester) async {
      await tester.pumpWidget(
        host(
          HAgendaWeekCell(
            lines: lines,
            moreLabel: (count) => '+$count horários',
            occupancyLabel: '6 de 9 h ocupadas',
            occupancy: 6 / 9,
            semanticLabel: 'Ana Paula',
          ),
        ),
      );
      expect(find.text('+2 horários'), findsOneWidget);
    });

    testWidgets('with large text it lists fewer and counts the ones left '
        'out', (tester) async {
      await tester.pumpWidget(
        host(
          HAgendaWeekCell(
            lines: lines,
            moreLabel: (count) => '+$count horários',
            occupancyLabel: '6 de 9 h ocupadas',
            occupancy: 6 / 9,
            semanticLabel: 'Ana Paula',
          ),
          scale: 2,
        ),
      );
      final shown = HAgendaWeekCell.visibleLines(
        lines: lines,
        width: 150,
        height: HAgendaScale.weekRowHeight,
        scaler: const TextScaler.linear(2),
        direction: TextDirection.ltr,
        occupancyLabel: '6 de 9 h ocupadas',
        moreLabel: (count) => '+$count horários',
      );
      expect(shown, lessThan(3));
      expect(find.text('+${lines.length - shown} horários'), findsOneWidget);
    });

    test('an empty day lists nothing', () {
      expect(
        HAgendaWeekCell.visibleLines(
          lines: const [],
          width: 150,
          height: 146,
          scaler: TextScaler.noScaling,
          direction: TextDirection.ltr,
        ),
        0,
      );
    });

    testWidgets('the whole cell opens the day, also with the keyboard', (
      tester,
    ) async {
      var opened = 0;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        host(
          HAgendaWeekCell(
            lines: lines.take(2).toList(),
            semanticLabel: 'Bianca, sáb, 28, 2 horários. Abrir o dia',
            focusNode: focus,
            onPressed: () => opened++,
          ),
        ),
      );
      await tester.tap(find.byType(HAgendaWeekCell));
      focus.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(opened, 2);
    });
  });

  group('HAgendaTimeline', () {
    testWidgets('places each piece by its time on the scale', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 700,
              child: HAgendaTimeline(
                hourLabel: (hour) => '$hour:00',
                hourHeight: HAgendaScale.hourHeightTouch,
                columns: const [
                  HAgendaColumn(
                    name: 'Ana Paula',
                    slots: [
                      HAgendaSlot(
                        startMinute: 10 * 60,
                        endMinute: 10 * 60 + 30,
                        child: SizedBox.expand(key: Key('piece')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byKey(const Key('piece')));
      // 30 minutes on the touch scale: 48, less the gap under the piece.
      expect(size.height, 48 - HAgendaScale.entryGap);
    });

    testWidgets('many professionals scroll sideways with the headers', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 500,
              height: 500,
              child: HAgendaTimeline(
                hourLabel: (hour) => '$hour:00',
                columns: [
                  for (var i = 0; i < 6; i++) HAgendaColumn(name: 'P$i'),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.text('P5'), findsOneWidget);
      final before = tester.getTopLeft(find.text('P0')).dx;
      await tester.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(-200, 0),
      );
      await tester.pump();
      expect(tester.getTopLeft(find.text('P0')).dx, lessThan(before));
    });

    testWidgets('shows the skeleton while loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: const Scaffold(
            body: HAgendaTimelineSkeleton(semanticLabel: 'Carregando a agenda'),
          ),
        ),
      );
      expect(find.byType(HSkeleton), findsWidgets);
      expect(find.bySemanticsLabel('Carregando a agenda'), findsOneWidget);
    });
  });

  group('HSidePanel', () {
    Widget host(HSidePanel panel, {double width = 1280}) => MaterialApp(
      theme: HoreliaTheme.light(),
      home: MediaQuery(
        data: MediaQueryData(size: Size(width, 800)),
        child: Scaffold(
          body: Align(alignment: Alignment.centerRight, child: panel),
        ),
      ),
    );

    testWidgets('is a panel 408 wide on a wide screen', (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(
          const HSidePanel(
            title: 'Detalhe do horário',
            closeLabel: 'Fechar',
            child: Text('conteúdo'),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(HSidePanel)).width,
        HAgendaScale.panelWidth,
      );
      expect(find.text('Detalhe do horário'), findsOneWidget);
    });

    testWidgets('closes with Esc, and not while sending', (tester) async {
      var closed = 0;
      await tester.pumpWidget(
        host(
          HSidePanel(
            title: 'Detalhe do horário',
            closeLabel: 'Fechar',
            wide: true,
            onClose: () => closed++,
            child: const Text('conteúdo'),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(closed, 1);

      await tester.pumpWidget(
        host(
          const HSidePanel(
            title: 'Detalhe do horário',
            closeLabel: 'Fechar',
            wide: true,
            child: Text('conteúdo'),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(closed, 1);
    });

    testWidgets('on a phone it is a sheet with a handle', (tester) async {
      await tester.pumpWidget(
        host(
          const HSidePanel(
            title: 'Detalhe do horário',
            closeLabel: 'Fechar',
            wide: false,
            child: Text('conteúdo'),
          ),
          width: 390,
        ),
      );
      final sheet = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(HSidePanel),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = sheet.decoration! as BoxDecoration;
      expect(decoration.borderRadius, HoreliaRadii.sheetRadius);
    });

    testWidgets('shows the skeleton while loading', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: HoreliaTheme.light(),
          home: const Scaffold(
            body: HSidePanelSkeleton(semanticLabel: 'Carregando o horário'),
          ),
        ),
      );
      expect(find.byType(HSkeleton), findsNWidgets(5));
    });
  });

  test('the agenda scale keeps 30 minutes at 48 with touch', () {
    expect(HAgendaScale.hourHeightTouch / 2, HoreliaSizes.touchTarget);
  });
}

void _noop() {}

Widget _cell({
  HAgendaWeekCellVariant variant = HAgendaWeekCellVariant.work,
  List<HAgendaWeekLine> lines = const [],
  double? occupancy,
  String? occupancyLabel,
  String? closedLabel,
}) => SizedBox(
  width: 150,
  height: HAgendaScale.weekRowHeight,
  child: HAgendaWeekCell(
    variant: variant,
    lines: lines,
    moreLabel: (count) => count == 1 ? '+1 horário' : '+$count horários',
    occupancy: occupancy,
    occupancyLabel: occupancyLabel,
    closedLabel: closedLabel,
    salonColor: _salon,
    onPressed: _noop,
    semanticLabel: 'célula',
  ),
);
