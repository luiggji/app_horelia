import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/demo/demo_appointments.dart';
import 'package:horelia_cliente/demo/demo_place_details.dart';
import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment.dart';
import 'package:horelia_core/horelia_core.dart';

import '../helpers/flow_e_fixtures.dart';

/// The same thing shows the same value on every screen of the
/// demonstration: an appointment says what its place's catalog says.
void main() {
  final now = wednesday.nowUtc();
  final demo = DemoAppointments(now);

  Iterable<(Appointment, AppointmentService)> lines() => [
    for (final appointment in demo.appointments)
      for (final service in appointment.services) (appointment, service),
  ];

  test('every service booked has the name, length and price of the '
      "place's catalog", () {
    final found = <String>[];
    for (final (appointment, line) in lines()) {
      final profile = DemoPlaceProfiles.byId(appointment.place.id)!;
      final service = profile.services
          .where((item) => item.name == line.name)
          .toList();
      expect(service, hasLength(1), reason: line.name);
      final prices = {
        service.single.price,
        for (final option in service.single.options) option.price,
      };
      final minutes = {
        service.single.durationMinutes,
        for (final option in service.single.options) option.durationMinutes,
      };
      final price = prices.contains(line.price)
          ? 'price ok'
          : 'price ${line.price.format()} not in the catalog';
      final length = minutes.contains(line.durationMinutes)
          ? 'length ok'
          : 'length ${line.durationMinutes} not in $minutes';
      found.add('${appointment.id} ${line.name}: $price, $length');
    }
    expect(
      found.where((line) => line.contains('not in')),
      isEmpty,
      reason: found.join('\n'),
    );
  });

  test('every professional booked is on the team of the place', () {
    for (final (appointment, line) in lines()) {
      final team = DemoPlaceProfiles.byId(appointment.place.id)!.team;
      expect(
        team.map((member) => member.name),
        contains(line.professionalName),
        reason: '${appointment.id} ${line.name}',
      );
      expect(line.professionalId, isNotNull);
    }
  });

  test('the place of an appointment is the place of its profile', () {
    for (final appointment in demo.appointments) {
      final profile = DemoPlaceProfiles.byId(appointment.place.id)!;
      expect(appointment.place.name, profile.summary.name);
      expect(appointment.place.initials, profile.identity.initials);
      expect(appointment.place.accentColor, profile.identity.accentColor);
      expect(
        appointment.place.addressLine,
        '${profile.street} · ${profile.neighborhood}',
        reason: appointment.place.name,
      );
    }
  });

  test('the total of an appointment is the sum of its services', () {
    for (final appointment in demo.appointments) {
      expect(
        appointment.total,
        Money.sum([for (final line in appointment.services) line.price]),
      );
    }
  });

  test('the price a place starts from is its cheapest service, and it '
      'offers the services the search finds it by', () {
    for (final place in DemoPlaces.all) {
      final services = DemoPlaceProfiles.byId(place.id)!.services;
      final cheapest = services
          .map((service) => service.price)
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
      expect(place.fromPrice, cheapest, reason: place.name);
      expect(
        services.map((service) => service.name).toSet(),
        containsAll(place.services),
        reason: place.name,
      );
    }
  });

  test('the card of a place and its profile agree', () {
    for (final place in DemoPlaces.all) {
      final profile = DemoPlaceProfiles.byId(place.id)!;
      expect(profile.summary, place);
      expect(
        profile.starCounts.fold<int>(0, (sum, count) => sum + count),
        place.reviewCount,
        reason: place.name,
      );
    }
  });
}
