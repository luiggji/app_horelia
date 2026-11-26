import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/appointments/data/models/appointment_dto.dart';
import 'package:horelia_cliente/features/booking/data/mappers/availability_mapper.dart';
import 'package:horelia_cliente/features/booking/data/models/availability_dto.dart';
import 'package:horelia_cliente/features/notifications/data/mappers/notification_mapper.dart';
import 'package:horelia_cliente/features/notifications/data/models/notification_dto.dart';
import 'package:horelia_core/horelia_core.dart';

/// The JSON fixtures of every client RPC that the database front publishes
/// (`supabase/tests/fixtures/rpc/<function>[.<case>].json`), parsed with the
/// real DTOs and mappers of the app: a key renamed or a shape changed on one
/// side breaks here (spec 005, contracts/rpc-cliente.md). Skipped while the
/// folder does not exist in this branch.
void main() {
  final folder = Directory('../../supabase/tests/fixtures/rpc');
  final zone = EstablishmentTimeZone.saoPaulo;
  String media(String path) => 'https://media.test/$path';

  /// How the app reads each function, by its name.
  final readers = <String, void Function(Object? answer)>{
    for (final function in [
      'get_my_appointment',
      'book_appointment',
      'confirm_attendance',
      'cancel_appointment',
      'reschedule_appointment',
      'set_appointment_reminder',
    ])
      function: (answer) => AppointmentMapper.toAppointment(
        AppointmentDto.read(answer),
        mediaUrl: media,
      ),
    'list_my_appointments': (answer) {
      final dto = MyAppointmentsDto.read(answer);
      AppointmentMapper.toUpcoming(dto, mediaUrl: media);
    },
    for (final function in ['get_availability_month', 'get_reschedule_month'])
      function: (answer) {
        final dto = AvailabilityMonthDto.read(answer);
        AvailabilityMapper.toMonth(
          dto,
          AvailabilityMapper.zoneOf(dto.timezone, zone),
        );
      },
    for (final function in [
      'get_available_slots',
      'get_nearest_slots',
      'get_reschedule_slots',
    ])
      function: (answer) {
        final dto = SlotsDto.read(answer);
        AvailabilityMapper.toSlots(
          dto,
          AvailabilityMapper.zoneOf(dto.timezone, zone),
        );
      },
    'join_waitlist': (answer) {
      final json = Map<String, Object?>.from(answer! as Map);
      for (final entry in json['entries']! as List<Object?>) {
        AppointmentMapper.toWaitlistItem(
          WaitlistItemDto.read(Map<String, Object?>.from(entry! as Map)),
        );
      }
    },
    'get_waitlist_offer': (answer) =>
        NotificationMapper.toOffer(WaitlistOfferDto.read(answer)),
    'list_my_notifications': (answer) =>
        NotificationMapper.toItems(NotificationDto.readList(answer)),
    'get_notification_channels': NotificationMapper.toChannels,
    'get_notification_preferences': NotificationMapper.toPreferences,
    'save_notification_preferences': NotificationMapper.toPreferences,
  };

  final files = folder.existsSync()
      ? (folder
            .listSync()
            .whereType<File>()
            .where((file) => file.path.endsWith('.json'))
            .toList()
          ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];

  test(
    'the fixtures folder of the database front',
    () => expect(files, isNotEmpty),
    skip: folder.existsSync()
        ? false
        : 'supabase/tests/fixtures/rpc is not in this branch yet',
  );

  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final function = name.split('.').first;
    final read = readers[function];
    test(
      'the app reads $name',
      () => read!(jsonDecode(file.readAsStringSync())),
      skip: read == null ? 'the app does not call $function' : false,
    );
  }
}
