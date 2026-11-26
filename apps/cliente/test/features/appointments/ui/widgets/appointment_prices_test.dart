import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

import '../../../../helpers/flow_e_fixtures.dart';
import '../../../../helpers/pump_app.dart';

/// Price mode and add-ons on the ticket (spec 005, as the contract sends
/// them).
void main() {
  final services = friday.services;

  test('one price is the total', () {
    expect(formatAppointmentTotal(l10n, friday), friday.total.format());
  });

  test('a price that varies says "a partir de"', () {
    final from = friday.copyWith(
      services: [
        services.first.copyWith(priceMode: PriceMode.from),
        ...services.skip(1),
      ],
    );
    expect(
      formatAppointmentTotal(l10n, from),
      l10n.appointmentTotalFrom(friday.total.format()),
    );
  });

  test('a service priced on site adds "sob avaliação"', () {
    final onRequest = friday.copyWith(
      services: [
        services.first.copyWith(priceMode: PriceMode.onRequest),
        ...services.skip(1),
      ],
    );
    expect(
      formatAppointmentTotal(l10n, onRequest),
      l10n.appointmentTotalPlusOnRequest(friday.total.format()),
    );
    expect(
      formatAppointmentTotal(l10n, onRequest.copyWith(total: Money.zero)),
      l10n.servicePriceOnRequest,
    );
  });

  test('who attends and the add-ons under each service', () {
    final service = services.first;
    expect(appointmentServiceDetail(l10n, service), service.professionalName);
    expect(
      appointmentServiceDetail(
        l10n,
        service.copyWith(addOnNames: const ['Hidratação', 'Franja']),
      ),
      '${service.professionalName} · '
      '${l10n.appointmentAddOns('Hidratação e Franja')}',
    );
    expect(
      appointmentServiceDetail(l10n, service.copyWith(professionalName: null)),
      isNull,
    );
  });
}
