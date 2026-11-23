import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

import '../helpers/golden.dart';

void _noop() {}

const Color _sage = Color(0xFF5E7A64);
const Color _terracotta = Color(0xFFA4573F);
const Color _petrol = Color(0xFF2F5D73);

/// November 2026 as on CLI-43: today is the 11th, the appointment is on the
/// 13th, the 14th is full and the place closes on Sundays.
List<HCalendarDay> _november() => [
  for (var day = 11; day <= 30; day++)
    if (DateTime.utc(2026, 11, day).weekday != DateTime.sunday)
      HCalendarDay(
        day: day,
        semanticLabel: 'dia $day',
        isToday: day == 11,
        isMarked: day == 13,
        availability: switch (day) {
          11 || 19 || 27 => HDayAvailability.few,
          14 => HDayAvailability.full,
          _ => HDayAvailability.available,
        },
      ),
];

const List<String> _weekdays = ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'];

const List<HCalendarLegendItem> _legend = [
  HCalendarLegendItem(
    availability: HDayAvailability.available,
    label: 'Com vagas',
  ),
  HCalendarLegendItem(
    availability: HDayAvailability.few,
    label: 'Poucas vagas',
  ),
  HCalendarLegendItem(availability: HDayAvailability.full, label: 'Lotado'),
];

HMonthCalendar _calendar({
  int? selected = 16,
  ValueChanged<int>? onDaySelected,
  VoidCallback? onPrevious,
  VoidCallback? onNext = _noop,
  List<HCalendarLegendItem> legend = _legend,
}) => HMonthCalendar(
  year: 2026,
  month: 11,
  title: 'Novembro de 2026',
  weekdayLabels: _weekdays,
  days: _november(),
  selectedDay: selected,
  onDaySelected: onDaySelected ?? (_) {},
  previousLabel: 'Mês anterior',
  nextLabel: 'Próximo mês',
  onPrevious: onPrevious,
  onNext: onNext,
  legend: legend,
);

HAppointmentCard _card({
  VoidCallback? onPressed = _noop,
  VoidCallback? onPromptAction = _noop,
  bool prompt = true,
}) => HAppointmentCard(
  weekday: 'SEX',
  day: '13',
  month: 'nov',
  time: '15:00',
  duration: '2h',
  placeName: 'Studio Bela Flor',
  placeLogo: const HSalonLogo(initials: 'BF', accent: _sage, size: 20),
  services: 'Escova modelada · Manicure em gel',
  status: const HTag(
    label: 'Confirmado',
    tone: HTagTone.success,
    icon: HoreliaIcons.selected,
  ),
  semanticLabel: 'Sexta, 13 de novembro, às 15:00, no Studio Bela Flor',
  onPressed: onPressed,
  promptLabel: prompt ? 'Você vem?' : null,
  promptActionLabel: prompt ? 'Confirmar presença' : null,
  onPromptAction: onPromptAction,
);

HAppointmentTicket _ticket({VoidCallback? onPlacePressed}) =>
    HAppointmentTicket(
      accentColor: _sage,
      placeLogo: const HSalonLogo(initials: 'BF', accent: _sage),
      placeName: 'Studio Bela Flor',
      placeAddress: 'Rua das Flores, 120 · Centro',
      dayLabel: 'SEXTA',
      day: '13 de novembro',
      timeLabel: 'HORÁRIO',
      time: '15:00',
      lines: const [
        HTicketLine(
          title: 'Escova modelada',
          detail: 'Ana Paula',
          time: '15:00',
        ),
        HTicketLine(title: 'Manicure em gel', detail: 'Bianca', time: '15:45'),
      ],
      totalLabel: 'Total, pago no salão',
      total: r'R$ 145,00',
      onPlacePressed: onPlacePressed,
      placeSemanticLabel: 'Abrir o Studio Bela Flor',
    );

void main() {
  const screen = 382.0;

  GoldenTestGroup components(double textScale) => GoldenTestGroup(
    columns: 2,
    children: scenarios(textScale, [
      ('Calendário do mês', stage(width: screen, _calendar())),
      (
        'Calendário sem legenda e sem escolha',
        stage(width: screen, _calendar(selected: null, legend: const [])),
      ),
      (
        'Horários do dia',
        stage(
          width: screen,
          Column(
            spacing: 12,
            children: [
              HTimeSlotGroup<String>(
                label: 'Manhã',
                icon: HoreliaIcons.morning,
                slots: const [
                  HTimeSlot(value: '09:00', label: '09:00'),
                  HTimeSlot(value: '10:30', label: '10:30'),
                  HTimeSlot(value: '11:00', label: '11:00'),
                ],
                selected: '10:30',
                onSelected: (_) {},
                semanticLabel: 'Horários da manhã',
              ),
              HTimeSlotGroup<String>(
                label: 'Tarde',
                icon: HoreliaIcons.afternoon,
                slots: const [
                  HTimeSlot(value: '13:30', label: '13:30'),
                  HTimeSlot(value: '14:00', label: '14:00'),
                  HTimeSlot(value: '15:00', label: '15:00'),
                  HTimeSlot(value: '16:30', label: '16:30'),
                  HTimeSlot(value: '17:00', label: '17:00'),
                ],
                selected: null,
                onSelected: (_) {},
                semanticLabel: 'Horários da tarde',
              ),
              HTimeSlotGroup<String>(
                label: 'Noite',
                icon: HoreliaIcons.evening,
                slots: const [HTimeSlot(value: '18:00', label: '18:00')],
                selected: null,
                onSelected: (_) {},
                semanticLabel: 'Horários da noite',
              ),
            ],
          ),
        ),
      ),
      (
        'Horário marcado: na lista',
        stage(
          width: screen,
          Column(
            spacing: 12,
            children: [
              _card(),
              const HAppointmentCard(
                weekday: 'TER',
                day: '17',
                month: 'nov',
                time: '09:30',
                duration: '40 min',
                placeName: 'Ateliê Íris',
                placeLogo: HSalonLogo(
                  initials: 'AÍ',
                  accent: _petrol,
                  size: 20,
                ),
                services: 'Design de sobrancelhas',
                status: HTag(
                  label: 'Aguardando o salão',
                  tone: HTagTone.warning,
                  icon: HoreliaIcons.time,
                ),
                semanticLabel: 'Terça, 17 de novembro',
                onPressed: _noop,
              ),
            ],
          ),
        ),
      ),
      ('Horário marcado: ingresso', stage(width: screen, _ticket())),
      (
        'Horário que já passou',
        stage(
          width: screen,
          const Column(
            spacing: 12,
            children: [
              HPastAppointmentCard(
                placeName: 'Studio Bela Flor',
                placeLogo: HSalonLogo(initials: 'BF', accent: _sage, size: 24),
                date: '2 de nov.',
                title: 'Manicure em gel',
                caption: r'com Bianca · R$ 85,00',
                linkLabel: 'Agendar de novo',
                onLink: _noop,
                actionLabel: 'Avaliar',
                onAction: _noop,
              ),
              HPastAppointmentCard(
                placeName: 'Espaço Dália',
                placeLogo: HSalonLogo(
                  initials: 'ED',
                  accent: _terracotta,
                  size: 24,
                ),
                date: '5 de out.',
                title: 'Limpeza de pele',
                caption: r'com Lívia · R$ 120,00',
                linkLabel: 'Agendar de novo',
                onLink: _noop,
                tag: HTag(label: 'Cancelado por você', tone: HTagTone.neutral),
              ),
            ],
          ),
        ),
      ),
      (
        'Lista de espera',
        stage(
          width: screen,
          const HWaitlistCard(
            title: 'Espaço Dália · Limpeza de pele',
            subtitle: 'Sáb, 14 nov · manhã ou tarde',
            actionLabel: 'Sair',
            actionSemanticLabel: 'Sair da lista de espera',
            onAction: _noop,
          ),
        ),
      ),
      (
        'Estrelas para dar nota',
        stage(
          width: 300,
          Column(
            spacing: 8,
            children: [
              HRatingInput(
                value: 5,
                onChanged: (_) {},
                starLabel: (stars) => '$stars estrelas',
                semanticLabel: 'Nota do lugar',
              ),
              HRatingInput(
                value: 3,
                onChanged: (_) {},
                starLabel: (stars) => '$stars estrelas',
                semanticLabel: 'Nota do lugar',
              ),
              HRatingInput(
                value: 0,
                onChanged: null,
                starLabel: (stars) => '$stars estrelas',
                semanticLabel: 'Nota do lugar',
              ),
            ],
          ),
        ),
      ),
      (
        'Opção',
        stage(
          width: 342,
          HOptionGroup<int>(
            options: const [
              HOption(value: 24, label: '24 horas antes'),
              HOption(value: 6, label: '6 horas antes'),
              HOption(value: 2, label: '2 horas antes'),
            ],
            value: 24,
            onChanged: (_) {},
            semanticLabel: 'Quando avisar você?',
          ),
        ),
      ),
      (
        'Alternador inteiro',
        stage(
          width: screen,
          Column(
            spacing: 12,
            children: [
              HSegmentedControl<int>(
                segments: const [
                  HSegment(value: 0, label: 'Próximos'),
                  HSegment(value: 1, label: 'Anteriores'),
                ],
                value: 0,
                onChanged: (_) {},
                semanticLabel: 'Próximos ou anteriores',
                expand: true,
              ),
              const SizedBox(
                width: 64,
                height: 64,
                child: HDashedBox(
                  color: Color(0xFFC9A7A3),
                  borderRadius: HoreliaRadii.thumbRadius,
                  child: Center(child: Icon(HoreliaIcons.photo)),
                ),
              ),
            ],
          ),
        ),
      ),
    ]),
  );

  group('flow E component goldens', () {
    for (final (suffix, scale) in [('', 1.0), ('_large', largeText)]) {
      unawaited(
        goldenTest(
          'flow E components$suffix',
          fileName: 'flow_e_components$suffix',
          pumpBeforeTest: precacheAndPumpOnce,
          builder: () => components(scale),
        ),
      );
    }
  });

  group('flow E components', () {
    Widget app(Widget child, {double width = 350}) => MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: MaterialApp(
        theme: HoreliaTheme.light(),
        home: Scaffold(
          body: Center(
            child: SizedBox(width: width, child: child),
          ),
        ),
      ),
    );

    testWidgets('the calendar picks a day and changes month', (tester) async {
      final picked = <int>[];
      var next = 0;
      await tester.pumpWidget(
        app(_calendar(onDaySelected: picked.add, onNext: () => next++)),
      );

      await tester.tap(find.text('18'));
      await tester.tap(find.bySemanticsLabel('Próximo mês'));
      // The month before is off, a day that is gone does not answer and a
      // closed day (Sunday the 15th) neither.
      await tester.tap(find.bySemanticsLabel('Mês anterior'));
      await tester.tap(find.text('5'));
      await tester.tap(find.text('15'));
      // A full day still opens, to offer the waitlist.
      await tester.tap(find.text('14'));

      expect(picked, [18, 14]);
      expect(next, 1);
      expect(
        tester.getSemantics(find.bySemanticsLabel('dia 16')),
        isSemantics(label: 'dia 16', isButton: true, isSelected: true),
      );
      expect(
        tester.getSize(find.bySemanticsLabel('dia 18')).height,
        HoreliaSizes.touchTarget,
      );
    });

    testWidgets('a day answers in 48 × 48 on a narrow phone, taking room from '
        'the card and the margin', (tester) async {
      // A phone 360 wide with the list margin of 20: the card of 320 is too
      // narrow for seven days of 48, so the calendar keeps 8 of the margin.
      await tester.pumpWidget(
        app(
          HMonthCalendar(
            margin: 20,
            year: 2026,
            month: 11,
            title: 'Novembro de 2026',
            weekdayLabels: _weekdays,
            days: _november(),
            selectedDay: 16,
            onDaySelected: (_) {},
            previousLabel: 'Mês anterior',
            nextLabel: 'Próximo mês',
          ),
          width: 360,
        ),
      );

      final day = tester.getRect(find.bySemanticsLabel('dia 18'));
      expect(day.width, greaterThanOrEqualTo(HoreliaSizes.touchTarget));
      expect(day.height, HoreliaSizes.touchTarget);
      expect(HMonthCalendar.marginFor(360, 20), 8);
      expect(
        tester.getSize(find.byType(DecoratedBox).first).width,
        HMonthCalendar.minWidth,
      );
      // The circle keeps its 44 and 6 from the edge of the card.
      final card = tester.getRect(find.byType(DecoratedBox).first);
      final sunday = tester.getRect(find.bySemanticsLabel('1'));
      expect(sunday.left, card.left + HoreliaSpacing.s4);
      expect(sunday.width, HoreliaSizes.touchTarget);
    });

    testWidgets('four times fit a row on a phone 360 wide', (tester) async {
      await tester.pumpWidget(
        app(
          HTimeSlotGroup<String>(
            label: 'Manhã',
            icon: HoreliaIcons.morning,
            slots: const [
              HTimeSlot(value: 'a', label: '09:00'),
              HTimeSlot(value: 'b', label: '10:30'),
              HTimeSlot(value: 'c', label: '11:00'),
              HTimeSlot(value: 'd', label: '11:30'),
            ],
            selected: 'a',
            onSelected: (_) {},
            semanticLabel: 'Horários da manhã',
          ),
          width: 320,
        ),
      );

      final times = tester
          .renderObjectList<RenderParagraph>(find.textContaining(':'))
          .toList();
      expect(times, hasLength(4));
      for (final time in times) {
        expect(
          time.didExceedMaxLines,
          isFalse,
          reason: time.text.toPlainText(),
        );
      }
    });

    testWidgets('the calendar of the boards keeps its margin and padding', (
      tester,
    ) async {
      await tester.pumpWidget(app(_calendar()));

      final day = tester.getRect(find.bySemanticsLabel('dia 18'));
      expect(day.width, moreOrLessEquals((350 - 12) / 7));
      expect(HMonthCalendar.marginFor(390, 20), 20);
      expect(HMonthCalendar.marginFor(double.infinity, 20), 20);
    });

    testWidgets('the calendar answers its intrinsic height', (tester) async {
      await tester.pumpWidget(
        app(IntrinsicHeight(child: _calendar()), width: 340),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getRect(find.bySemanticsLabel('dia 18')).width,
        greaterThanOrEqualTo(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('the first day sits under its day of the week', (tester) async {
      await tester.pumpWidget(app(_calendar()));

      // 1 November 2026 is a Sunday, the first column.
      final first = tester.getCenter(find.text('1'));
      final sunday = tester.getCenter(find.text('D'));
      expect(first.dx, moreOrLessEquals(sunday.dx, epsilon: 1));
      // The 7th is a Saturday, the last column.
      final seventh = tester.getCenter(find.text('7'));
      expect(seventh.dx, greaterThan(tester.getCenter(find.text('6')).dx));
      expect(seventh.dy, moreOrLessEquals(first.dy, epsilon: 1));
    });

    testWidgets('a time slot answers the tap and marks the chosen one', (
      tester,
    ) async {
      String? picked;
      await tester.pumpWidget(
        app(
          HTimeSlotGroup<String>(
            label: 'Manhã',
            icon: HoreliaIcons.morning,
            slots: const [
              HTimeSlot(value: 'a', label: '09:00'),
              HTimeSlot(value: 'b', label: '10:30'),
            ],
            selected: 'a',
            onSelected: (value) => picked = value,
            semanticLabel: 'Horários da manhã',
          ),
        ),
      );

      await tester.tap(find.text('10:30'));

      expect(picked, 'b');
      expect(find.bySemanticsLabel('Horários da manhã'), findsOneWidget);
      expect(
        tester.widget<HChip>(find.widgetWithText(HChip, '09:00')).selected,
        isTrue,
      );
    });

    testWidgets('the stars give a rating and read the chosen one', (
      tester,
    ) async {
      var rating = 0;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => HRatingInput(
              value: rating,
              onChanged: (value) => setState(() => rating = value),
              starLabel: (stars) => '$stars estrelas',
              semanticLabel: 'Nota do lugar',
            ),
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('4 estrelas'));
      await tester.pump();

      expect(rating, 4);
      expect(
        tester.getSemantics(find.bySemanticsLabel('4 estrelas')),
        isSemantics(label: '4 estrelas', isChecked: true),
      );
      expect(
        tester.getSize(find.bySemanticsLabel('1 estrelas')),
        const Size.square(HoreliaSizes.touchTarget),
      );
    });

    testWidgets('an option row picks its value', (tester) async {
      var lead = 24;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => HOptionGroup<int>(
              options: const [
                HOption(value: 24, label: '24 horas antes'),
                HOption(value: 2, label: '2 horas antes'),
              ],
              value: lead,
              onChanged: (value) => setState(() => lead = value),
              semanticLabel: 'Quando avisar você?',
            ),
          ),
        ),
      );

      await tester.tap(find.text('2 horas antes'));
      await tester.pump();

      expect(lead, 2);
      expect(
        tester.getSemantics(find.text('2 horas antes')),
        isSemantics(label: '2 horas antes', isChecked: true),
      );
    });

    testWidgets('the appointment card opens and confirms from the footer', (
      tester,
    ) async {
      var opened = 0;
      var confirmed = 0;
      await tester.pumpWidget(
        app(
          _card(onPressed: () => opened++, onPromptAction: () => confirmed++),
        ),
      );

      await tester.tap(
        find.bySemanticsLabel(
          'Sexta, 13 de novembro, às 15:00, no Studio Bela Flor',
        ),
      );
      await tester.tap(find.text('Confirmar presença'));

      expect(opened, 1);
      expect(confirmed, 1);
    });

    testWidgets('the appointment card has no footer without a question', (
      tester,
    ) async {
      await tester.pumpWidget(app(_card(prompt: false)));

      expect(find.byType(HButton), findsNothing);
    });

    testWidgets('a past appointment books again and opens the review', (
      tester,
    ) async {
      var again = 0;
      var review = 0;
      await tester.pumpWidget(
        app(
          HPastAppointmentCard(
            placeName: 'Studio Bela Flor',
            placeLogo: const HSalonLogo(
              initials: 'BF',
              accent: _sage,
              size: 24,
            ),
            date: '2 de nov.',
            title: 'Manicure em gel',
            caption: r'com Bianca · R$ 85,00',
            linkLabel: 'Agendar de novo',
            onLink: () => again++,
            actionLabel: 'Avaliar',
            onAction: () => review++,
          ),
        ),
      );

      await tester.tap(find.text('Agendar de novo'));
      await tester.tap(find.text('Avaliar'));

      expect(again, 1);
      expect(review, 1);
      expect(
        tester.getSize(find.bySemanticsLabel('Avaliar')).height,
        HoreliaSizes.touchTarget,
      );
    });

    testWidgets('a past appointment shows a note instead of the button', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const HPastAppointmentCard(
            placeName: 'Studio Bela Flor',
            placeLogo: HSalonLogo(initials: 'BF', accent: _sage, size: 24),
            date: '19 de out.',
            title: 'Progressiva',
            caption: r'com Ana Paula · R$ 220,00',
            linkLabel: 'Agendar de novo',
            onLink: _noop,
            note: Text('Você avaliou'),
          ),
        ),
      );

      expect(find.text('Você avaliou'), findsOneWidget);
    });

    testWidgets('the waitlist card names what its link does', (tester) async {
      var left = 0;
      await tester.pumpWidget(
        app(
          HWaitlistCard(
            title: 'Espaço Dália · Limpeza de pele',
            subtitle: 'Sáb, 14 nov · manhã ou tarde',
            actionLabel: 'Sair',
            actionSemanticLabel: 'Sair da lista de espera',
            onAction: () => left++,
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('Sair da lista de espera'));

      expect(left, 1);
    });

    testWidgets('the ticket opens the place only when it can', (tester) async {
      var opened = 0;
      await tester.pumpWidget(app(_ticket(onPlacePressed: () => opened++)));

      await tester.tap(find.bySemanticsLabel('Abrir o Studio Bela Flor'));
      expect(opened, 1);
      expect(find.byIcon(HoreliaIcons.open), findsOneWidget);

      await tester.pumpWidget(app(_ticket()));
      expect(find.byIcon(HoreliaIcons.open), findsNothing);
      expect(find.text('Total, pago no salão'), findsOneWidget);
    });

    testWidgets('the segmented control shares the width when it expands', (
      tester,
    ) async {
      var value = 0;
      await tester.pumpWidget(
        app(
          StatefulBuilder(
            builder: (context, setState) => HSegmentedControl<int>(
              segments: const [
                HSegment(value: 0, label: 'Próximos'),
                HSegment(value: 1, label: 'Anteriores'),
              ],
              value: value,
              onChanged: (next) => setState(() => value = next),
              semanticLabel: 'Próximos ou anteriores',
              expand: true,
            ),
          ),
        ),
      );

      final first = tester.getSize(find.bySemanticsLabel('Próximos'));
      final second = tester.getSize(find.bySemanticsLabel('Anteriores'));
      expect(first.width, second.width);
      expect(first.width, greaterThan(160));

      await tester.tap(find.text('Anteriores'));
      await tester.pump();
      expect(value, 1);
    });
  });
}
