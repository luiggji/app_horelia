import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/services/demo_salon_agenda_service.dart';
import 'package:horelia_negocios/features/clients/data/services/demo_clients_service.dart';
import 'package:horelia_negocios/features/salon_booking/data/services/salon_booking_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Booking for the client in the demonstration: the free slots, the
/// fit-in and its refusals, as the functions of specs 005 and 008 answer,
/// on the agenda of the demonstration. Nothing leaves the browser.
class DemoSalonBookingService implements SalonBookingService {
  DemoSalonBookingService({
    required this._agenda,
    required this._clients,
    required this._services,
    this._clock = const SystemClock(),
  });

  final DemoSalonAgendaService _agenda;
  final DemoClientsService _clients;
  final SalonServicesRepository _services;
  final Clock _clock;

  static final EstablishmentTimeZone _zone = EstablishmentTimeZone.saoPaulo;
  static const Duration _step = Duration(minutes: 30);

  DateTime get _now => _clock.nowUtc();

  static PostgrestException _refusal(String code, [Object? detail]) =>
      PostgrestException(
        message: code,
        code: 'P0001',
        details: detail == null ? null : jsonEncode(detail),
      );

  /// Each line with its service, length and professional (the first free
  /// one of the service for "Sem preferência" is chosen later).
  Future<List<({SalonService service, Duration length, String? staff})>> _lines(
    String establishmentId,
    List<Map<String, Object?>> lines,
  ) async {
    final loaded = await _services.load(establishmentId);
    final services = switch (loaded) {
      Success(:final value) => value,
      Failure() => throw _refusal('service_unavailable'),
    };
    if (lines.isEmpty || lines.length > 5) {
      throw _refusal('invalid_service_choice');
    }
    return [
      for (final line in lines)
        () {
          final service = services.byId('${line['service_id']}');
          if (service == null || !service.visibleToClient) {
            throw _refusal('service_unavailable');
          }
          final variant = service.variants
              .where((v) => v.id == line['variant_id'])
              .firstOrNull;
          final addons = JsonReader.strings(line['addon_ids']);
          final length =
              (variant?.duration ?? service.duration ?? _step) +
              service.addons
                  .where((a) => addons.contains(a.id))
                  .fold(
                    Duration.zero,
                    (sum, a) => sum + (a.duration ?? Duration.zero),
                  );
          return (
            service: service,
            length: length,
            staff: JsonReader.string(line['staff_member_id']),
          );
        }(),
    ];
  }

  /// The professionals of [lines] starting at [start] when every service
  /// fits one after the other in a working day without anything in the way;
  /// null when it does not.
  List<String>? _fit(
    String establishmentId,
    List<({SalonService service, Duration length, String? staff})> lines,
    DateTime start,
  ) {
    var at = start;
    final chosen = <String>[];
    for (final line in lines) {
      final candidates = line.staff == null
          ? [
              for (final person in line.service.staff)
                if (person.active) person.id,
            ]
          : [line.staff!];
      final ends = at.add(line.length);
      String? free;
      for (final staff in candidates) {
        final work = _agenda.workOf(staff, at);
        if (!work.open ||
            at.isBefore(work.startsAt) ||
            ends.isAfter(work.endsAt)) {
          continue;
        }
        if (_agenda.busyOf(establishmentId, staff, at, ends).isEmpty) {
          free = staff;
          break;
        }
      }
      if (free == null) return null;
      chosen.add(free);
      at = ends;
    }
    return chosen;
  }

  List<DateTime> _slotsOf(
    String establishmentId,
    List<({SalonService service, Duration length, String? staff})> lines,
    ZonedDateTime day,
  ) {
    final slots = <DateTime>[];
    var at = ZonedDateTime.local(_zone, day.year, day.month, day.day, 9).utc;
    final end = ZonedDateTime.local(
      _zone,
      day.year,
      day.month,
      day.day,
      18,
    ).utc;
    while (at.isBefore(end)) {
      if (at.isAfter(_now) && _fit(establishmentId, lines, at) != null) {
        slots.add(at);
      }
      at = at.add(_step);
    }
    return slots;
  }

  static String _iso(ZonedDateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  @override
  Future<Object?> getAvailabilityMonth({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required int year,
    required int month,
  }) async {
    final parsed = await _lines(establishmentId, lines);
    final today = ZonedDateTime.fromUtc(_now, _zone).startOfDay();
    final days = <Map<String, Object?>>[];
    var day = ZonedDateTime.local(_zone, year, month, 1);
    while (day.month == month) {
      final String level;
      if (day.isBefore(today) ||
          !_agenda.workOf('', day.utc.add(const Duration(hours: 12))).open) {
        level = 'closed';
      } else {
        final count = _slotsOf(establishmentId, parsed, day).length;
        level = count == 0
            ? 'full'
            : count <= 3
            ? 'few'
            : 'available';
      }
      days.add({'date': _iso(day), 'level': level});
      day = day.plusDays(1);
    }
    final first = ZonedDateTime.local(_zone, year, month, 1);
    return {
      'year': year,
      'month': month,
      'today': _iso(today),
      'has_previous': first.isAfter(today),
      'has_next': true,
      'timezone': _zone.name,
      'days': days,
    };
  }

  @override
  Future<Object?> getAvailableSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required String date,
  }) async {
    final parsed = await _lines(establishmentId, lines);
    final parts = date.split('-').map(int.parse).toList();
    final day = ZonedDateTime.local(_zone, parts[0], parts[1], parts[2]);
    return {
      'date': date,
      'slots': [
        for (final slot in _slotsOf(establishmentId, parsed, day))
          slot.toIso8601String(),
      ],
      'timezone': _zone.name,
    };
  }

  @override
  Future<Object?> getNearestSlots({
    required String establishmentId,
    required List<Map<String, Object?>> lines,
    required DateTime around,
  }) async {
    final parsed = await _lines(establishmentId, lines);
    final found = <DateTime>[];
    var day = ZonedDateTime.fromUtc(around, _zone).startOfDay();
    for (var i = 0; i < 7 && found.length < 3; i++) {
      for (final slot in _slotsOf(establishmentId, parsed, day)) {
        if (slot != around && slot.isAfter(around) && found.length < 3) {
          found.add(slot);
        }
      }
      day = day.plusDays(1);
    }
    return {
      'slots': [for (final slot in found) slot.toIso8601String()],
      'timezone': _zone.name,
    };
  }

  ({String name, String phone, bool hasApp}) _client(String clientId) {
    final contact = _clients.contactOf(clientId);
    if (contact == null) throw _refusal('client_unavailable');
    return contact;
  }

  static void _checkNote(String? note) {
    if ((note?.length ?? 0) > 300) throw _refusal('note_too_long', 300);
  }

  @override
  Future<Object?> bookAppointmentByEstablishment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required DateTime startsAt,
    required String requestId,
    String? staffNote,
  }) async {
    _checkNote(staffNote);
    final client = _client(clientId);
    final parsed = await _lines(establishmentId, lines);
    final staff = startsAt.isAfter(_now)
        ? _fit(establishmentId, parsed, startsAt)
        : null;
    if (staff == null) throw _refusal('slot_unavailable');
    return await _agenda.bookBySalon(
      establishmentId: establishmentId,
      clientId: clientId,
      clientName: client.name,
      whatsapp: client.phone,
      hasApp: client.hasApp,
      services: [
        for (final (index, line) in parsed.indexed)
          (
            staffMemberId: staff[index],
            serviceName: line.service.name,
            minutes: line.length.inMinutes,
          ),
      ],
      startsAt: startsAt,
      fitIn: false,
      outsideSchedule: false,
      staffNote: staffNote,
    );
  }

  @override
  Future<Object?> fitInAppointment({
    required String establishmentId,
    required String clientId,
    required List<Map<String, Object?>> lines,
    required String localDate,
    required String localTime,
    required bool confirmOutsideHours,
    required String requestId,
    String? staffNote,
  }) async {
    _checkNote(staffNote);
    final client = _client(clientId);
    final parsed = await _lines(establishmentId, lines);
    for (final (index, line) in parsed.indexed) {
      if (line.staff == null) throw _refusal('professional_required', index);
    }
    final day = localDate.split('-').map(int.parse).toList();
    final time = localTime.split(':').map(int.parse).toList();
    final startsAt = ZonedDateTime.local(
      _zone,
      day[0],
      day[1],
      day[2],
      time[0],
      time[1],
    ).utc;
    if (startsAt.isBefore(_now.subtract(const Duration(minutes: 1)))) {
      throw _refusal('start_in_past');
    }
    final conflicts = <Map<String, Object?>>[];
    final outside = <Map<String, Object?>>[];
    var at = startsAt;
    for (final line in parsed) {
      final ends = at.add(line.length);
      for (final busy in _agenda.busyOf(
        establishmentId,
        line.staff!,
        at,
        ends,
      )) {
        conflicts.add({
          'kind': busy.kind,
          'starts_at': busy.startsAt.toIso8601String(),
          'ends_at': busy.endsAt.toIso8601String(),
          'client_name': ?busy.client,
        });
      }
      final work = _agenda.workOf(line.staff!, at);
      if (!work.open ||
          at.isBefore(work.startsAt) ||
          ends.isAfter(work.endsAt)) {
        outside.add({
          'staff_member_id': line.staff,
          'display_name': line.service.staff
              .firstWhere(
                (s) => s.id == line.staff,
                orElse: () => const ServiceStaff(id: '', displayName: ''),
              )
              .displayName,
          'reason': work.open ? 'outside_schedule' : 'closed_day',
        });
      }
      at = ends;
    }
    if (conflicts.isNotEmpty) throw _refusal('agenda_conflict', conflicts);
    if (outside.isNotEmpty && !confirmOutsideHours) {
      throw _refusal('outside_hours', outside);
    }
    return await _agenda.bookBySalon(
      establishmentId: establishmentId,
      clientId: clientId,
      clientName: client.name,
      whatsapp: client.phone,
      hasApp: client.hasApp,
      services: [
        for (final line in parsed)
          (
            staffMemberId: line.staff!,
            serviceName: line.service.name,
            minutes: line.length.inMinutes,
          ),
      ],
      startsAt: startsAt,
      fitIn: true,
      outsideSchedule: outside.isNotEmpty,
      staffNote: staffNote,
    );
  }

  // ---- reschedule by the salon ----

  /// The services of [appointmentId] with the professionals of [moves].
  List<({String itemId, String staff, String serviceName, int minutes})> _moved(
    String appointmentId,
    List<Map<String, Object?>> moves,
  ) {
    final services = _agenda.servicesOf(appointmentId);
    if (services == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    final byItem = {
      for (final move in moves)
        '${move['item_id']}': '${move['staff_member_id']}',
    };
    for (final item in byItem.keys) {
      if (!services.any((s) => s.itemId == item)) {
        throw _refusal('invalid_request');
      }
    }
    return [
      for (final service in services)
        (
          itemId: service.itemId,
          staff: byItem[service.itemId] ?? service.staffMemberId,
          serviceName: service.serviceName,
          minutes: service.minutes,
        ),
    ];
  }

  ({String establishmentId, DateTime startsAt, bool open}) _openState(
    String appointmentId,
  ) {
    final state = _agenda.appointmentState(appointmentId);
    if (state == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    return state;
  }

  bool _movedFits(
    String establishmentId,
    String appointmentId,
    List<({String itemId, String staff, String serviceName, int minutes})>
    items,
    DateTime start,
  ) {
    var at = start;
    for (final item in items) {
      final ends = at.add(Duration(minutes: item.minutes));
      final work = _agenda.workOf(item.staff, at);
      if (!work.open ||
          at.isBefore(work.startsAt) ||
          ends.isAfter(work.endsAt) ||
          _agenda
              .busyOf(
                establishmentId,
                item.staff,
                at,
                ends,
                except: appointmentId,
              )
              .isNotEmpty) {
        return false;
      }
      at = ends;
    }
    return true;
  }

  List<DateTime> _movedSlots(
    String establishmentId,
    String appointmentId,
    List<({String itemId, String staff, String serviceName, int minutes})>
    items,
    ZonedDateTime day,
  ) {
    final slots = <DateTime>[];
    var at = ZonedDateTime.local(_zone, day.year, day.month, day.day, 9).utc;
    final end = ZonedDateTime.local(
      _zone,
      day.year,
      day.month,
      day.day,
      18,
    ).utc;
    while (at.isBefore(end)) {
      if (at.isAfter(_now) &&
          _movedFits(establishmentId, appointmentId, items, at)) {
        slots.add(at);
      }
      at = at.add(_step);
    }
    return slots;
  }

  @override
  Future<Object?> getSalonRescheduleMonth({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required int year,
    required int month,
  }) async {
    final state = _openState(appointmentId);
    final items = _moved(appointmentId, moves);
    final today = ZonedDateTime.fromUtc(_now, _zone).startOfDay();
    final days = <Map<String, Object?>>[];
    var day = ZonedDateTime.local(_zone, year, month, 1);
    while (day.month == month) {
      final String level;
      if (day.isBefore(today) ||
          !_agenda.workOf('', day.utc.add(const Duration(hours: 12))).open) {
        level = 'closed';
      } else {
        final count = _movedSlots(
          state.establishmentId,
          appointmentId,
          items,
          day,
        ).length;
        level = count == 0
            ? 'full'
            : count <= 3
            ? 'few'
            : 'available';
      }
      days.add({'date': _iso(day), 'level': level});
      day = day.plusDays(1);
    }
    return {
      'year': year,
      'month': month,
      'today': _iso(today),
      'has_previous': ZonedDateTime.local(_zone, year, month, 1).isAfter(today),
      'has_next': true,
      'timezone': _zone.name,
      'days': days,
    };
  }

  @override
  Future<Object?> getSalonRescheduleSlots({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    required String date,
  }) async {
    final state = _openState(appointmentId);
    final items = _moved(appointmentId, moves);
    final parts = date.split('-').map(int.parse).toList();
    final day = ZonedDateTime.local(_zone, parts[0], parts[1], parts[2]);
    return {
      'date': date,
      'slots': [
        for (final slot in _movedSlots(
          state.establishmentId,
          appointmentId,
          items,
          day,
        ))
          slot.toIso8601String(),
      ],
      'timezone': _zone.name,
    };
  }

  @override
  Future<Object?> rescheduleAppointmentByEstablishment({
    required String appointmentId,
    required List<Map<String, Object?>> moves,
    DateTime? startsAt,
    String? localDate,
    String? localTime,
    bool confirmOutsideHours = false,
  }) async {
    final state = _openState(appointmentId);
    if (!state.open) {
      throw PostgrestException(
        message: 'invalid_appointment_status',
        code: 'P0001',
        details: state.startsAt.isAfter(_now)
            ? 'cancelled_by_client'
            : 'started',
      );
    }
    if ((startsAt == null) == (localDate == null || localTime == null)) {
      throw _refusal('invalid_request');
    }
    final items = _moved(appointmentId, moves);
    final staffByItem = {for (final item in items) item.itemId: item.staff};
    if (startsAt != null) {
      if (!startsAt.isAfter(_now) ||
          !_movedFits(state.establishmentId, appointmentId, items, startsAt)) {
        throw _refusal('slot_unavailable');
      }
      return await _agenda.rescheduleBySalon(
        appointmentId: appointmentId,
        startsAt: startsAt,
        staffByItem: staffByItem,
        fitIn: false,
      );
    }
    final day = localDate!.split('-').map(int.parse).toList();
    final time = localTime!.split(':').map(int.parse).toList();
    final start = ZonedDateTime.local(
      _zone,
      day[0],
      day[1],
      day[2],
      time[0],
      time[1],
    ).utc;
    if (start.isBefore(_now.subtract(const Duration(minutes: 1)))) {
      throw _refusal('start_in_past');
    }
    final conflicts = <Map<String, Object?>>[];
    final outside = <Map<String, Object?>>[];
    var at = start;
    for (final item in items) {
      final ends = at.add(Duration(minutes: item.minutes));
      for (final busy in _agenda.busyOf(
        state.establishmentId,
        item.staff,
        at,
        ends,
        except: appointmentId,
      )) {
        conflicts.add({
          'kind': busy.kind,
          'starts_at': busy.startsAt.toIso8601String(),
          'ends_at': busy.endsAt.toIso8601String(),
          'client_name': ?busy.client,
        });
      }
      final work = _agenda.workOf(item.staff, at);
      if (!work.open ||
          at.isBefore(work.startsAt) ||
          ends.isAfter(work.endsAt)) {
        outside.add({
          'staff_member_id': item.staff,
          'display_name': _agenda.staffNameOf(item.staff),
          'reason': work.open ? 'outside_schedule' : 'closed_day',
        });
      }
      at = ends;
    }
    if (conflicts.isNotEmpty) throw _refusal('agenda_conflict', conflicts);
    if (outside.isNotEmpty && !confirmOutsideHours) {
      throw _refusal('outside_hours', outside);
    }
    return await _agenda.rescheduleBySalon(
      appointmentId: appointmentId,
      startsAt: start,
      staffByItem: staffByItem,
      fitIn: true,
    );
  }
}
