import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_ui/horelia_ui.dart';

void main() {
  Widget ticket({
    Widget? status,
    String address = 'Rua das Flores, 120 · Centro',
  }) => MaterialApp(
    theme: HoreliaTheme.light(),
    home: Scaffold(
      body: HAppointmentTicket(
        accentColor: const Color(0xFF5E7A64),
        placeLogo: const HSalonLogo(initials: 'BF', accent: Color(0xFF5E7A64)),
        placeName: 'Studio Bela Flor',
        placeAddress: address,
        dayLabel: 'SEXTA',
        day: '13 de novembro',
        timeLabel: 'HORÁRIO',
        time: '15:00',
        status: status,
        lines: const [HTicketLine(title: 'Escova modelada', time: '15:00')],
        totalLabel: 'Total, pago no salão',
        total: r'R$ 60,00',
      ),
    ),
  );

  testWidgets('the ticket shows its situation under the day and the time', (
    tester,
  ) async {
    await tester.pumpWidget(
      ticket(
        status: const HTag(
          label: 'Aguardando o salão confirmar',
          tone: HTagTone.warning,
          icon: HoreliaIcons.time,
        ),
      ),
    );

    final tag = find.text('Aguardando o salão confirmar');
    expect(tag, findsOneWidget);
    expect(
      tester.getTopLeft(tag).dy,
      greaterThan(tester.getBottomLeft(find.text('13 de novembro')).dy),
    );
    expect(
      tester.getBottomLeft(tag).dy,
      lessThan(tester.getTopLeft(find.text('Escova modelada')).dy),
    );
  });

  testWidgets('the ticket has no room for a situation it does not have', (
    tester,
  ) async {
    await tester.pumpWidget(ticket());
    final without = tester.getSize(find.byType(HAppointmentTicket));
    await tester.pumpWidget(ticket(status: const SizedBox(height: 24)));
    final withStatus = tester.getSize(find.byType(HAppointmentTicket));

    expect(withStatus.height, greaterThan(without.height));
  });

  testWidgets('a place whose address is not shown has no address line', (
    tester,
  ) async {
    await tester.pumpWidget(ticket());
    final withAddress = tester.getSize(find.byType(HAppointmentTicket));
    await tester.pumpWidget(ticket(address: ''));
    final without = tester.getSize(find.byType(HAppointmentTicket));

    expect(find.text('Rua das Flores, 120 · Centro'), findsNothing);
    expect(without.height, lessThan(withAddress.height));
  });
}
