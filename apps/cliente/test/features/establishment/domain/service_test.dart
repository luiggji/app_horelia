import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../helpers/flow_c_fixtures.dart';

void main() {
  group('ServiceChoice', () {
    test('a service without options costs and lasts what it says', () {
      const choice = ServiceChoice(service: escova);

      expect(choice.isComplete, isTrue);
      expect(choice.price, const Money.fromReais(60));
      expect(choice.durationMinutes, 45);
      expect(choice.option, isNull);
      expect(choice.addOns, isEmpty);
    });

    test('a service with options is incomplete until one is chosen', () {
      const choice = ServiceChoice(service: progressiva);

      expect(choice.isComplete, isFalse);
      // Until then it shows the lowest price and the usual time.
      expect(choice.price, const Money.fromReais(180));
      expect(choice.durationMinutes, 150);
    });

    test('the option replaces the price and the time; extras add to them', () {
      const choice = ServiceChoice(
        service: progressiva,
        optionId: 'medio',
        addOnIds: ['hidratacao'],
      );

      expect(choice.isComplete, isTrue);
      expect(choice.option?.name, 'Médio');
      expect(choice.addOns.single.name, 'Hidratação');
      expect(choice.price, const Money.fromReais(260));
      expect(choice.durationMinutes, 170);
    });

    test('an option or an extra the service does not have is ignored', () {
      const choice = ServiceChoice(
        service: progressiva,
        optionId: 'gigante',
        addOnIds: ['brilho'],
      );

      expect(choice.isComplete, isFalse);
      expect(choice.addOns, isEmpty);
      expect(choice.price, const Money.fromReais(180));
    });

    test('the code carries the service, the option and the extras', () {
      expect(const ServiceChoice(service: escova).code, 'escova');
      expect(
        const ServiceChoice(service: progressiva, optionId: 'curto').code,
        'progressiva~curto',
      );
      expect(
        const ServiceChoice(
          service: progressiva,
          optionId: 'medio',
          addOnIds: ['hidratacao'],
        ).code,
        'progressiva~medio~hidratacao',
      );
      // An extra without an option keeps the place of the option empty.
      expect(
        const ServiceChoice(
          service: progressiva,
          addOnIds: ['hidratacao'],
        ).code,
        'progressiva~~hidratacao',
      );
    });

    test('a code reads back as the same choice', () {
      for (final choice in const [
        ServiceChoice(service: escova),
        ServiceChoice(service: progressiva, optionId: 'curto'),
        ServiceChoice(
          service: progressiva,
          optionId: 'medio',
          addOnIds: ['hidratacao'],
        ),
        ServiceChoice(service: progressiva, addOnIds: ['hidratacao']),
      ]) {
        expect(ServiceChoice.fromCode(choice.code, studioServices), choice);
      }
    });

    test('a code of another place or with unknown parts is cleaned', () {
      expect(ServiceChoice.fromCode('massagem', studioServices), isNull);
      expect(
        ServiceChoice.fromCode('progressiva~gigante~brilho', studioServices),
        const ServiceChoice(service: progressiva),
      );
    });
  });

  group('ServiceChoices', () {
    const chosen = [
      ServiceChoice(service: escova),
      ServiceChoice(service: manicure),
    ];

    test('add up the prices and the times', () {
      expect(chosen.totalPrice, const Money.fromReais(145));
      expect(chosen.totalMinutes, 120);
      expect(const <ServiceChoice>[].totalPrice, Money.zero);
      expect(const <ServiceChoice>[].totalMinutes, 0);
    });

    test('tell whether a service is among them', () {
      expect(chosen.hasService('manicure'), isTrue);
      expect(chosen.hasService('progressiva'), isFalse);
    });
  });

  test('a service has options only when it lists some', () {
    expect(escova.hasOptions, isFalse);
    expect(progressiva.hasOptions, isTrue);
  });
}
