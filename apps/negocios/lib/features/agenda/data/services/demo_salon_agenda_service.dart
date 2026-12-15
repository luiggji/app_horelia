import 'dart:async';
import 'dart:convert';

import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/demo/demo_ids.dart';
import 'package:horelia_negocios/features/agenda/data/services/agenda_signals.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The agenda of the demonstration, answered exactly as the functions of
/// rpc-salao.md, until they are in the cloud project (Frente 37). It keeps
/// its records in memory, applies the same rules the database will (who
/// sees what, the actions allowed now, the refusals) and sends a signal on
/// the agenda topics after each change, as the Realtime will.
class DemoSalonAgendaService implements SalonAgendaService, AgendaSignals {
  DemoSalonAgendaService({this._clock = const SystemClock()});

  final Clock _clock;
  final StreamController<String> _changes = StreamController.broadcast();
  final EstablishmentTimeZone _zone = EstablishmentTimeZone.saoPaulo;

  final Map<String, _Appointment> _appointments = {};
  final Map<String, _Block> _blocks = {};
  final List<_History> _history = [];
  bool _seeded = false;
  int _nextId = 1;

  static const Map<String, String> _salonNames = {
    DemoIds.belaFlor: 'Studio Bela Flor',
    DemoIds.dalia: 'Espaço Dália',
    DemoIds.primavera: 'Salão Primavera',
    DemoIds.irisInvitation: 'Ateliê Íris',
  };

  static const List<(String, String, int)> _staff = [
    (DemoIds.anaPaula, 'Ana Paula', 1),
    (DemoIds.bianca, 'Bianca', 2),
    (DemoIds.carla, 'Carla', 3),
    (DemoIds.juliana, 'Juliana', 4),
  ];

  /// The tolerance before "faltou" can be marked (frozen rules, Q8).
  static const Duration _tolerance = Duration(minutes: 15);

  /// The cleaning time after each service.
  static const Duration _buffer = Duration(minutes: 15);

  DateTime get _now => _clock.nowUtc();

  ZonedDateTime get _today => ZonedDateTime.fromUtc(_now, _zone).startOfDay();

  DateTime _at(ZonedDateTime day, int hour, [int minute = 0]) =>
      ZonedDateTime.local(
        _zone,
        day.year,
        day.month,
        day.day,
        hour,
        minute,
      ).utc;

  String _id(String prefix) =>
      '$prefix-0000-4000-8000-${(_nextId++).toString().padLeft(12, '0')}';

  // ---- signals -------------------------------------------------------------

  @override
  Stream<void> watch(String topic) =>
      _changes.stream.where((changed) => topic.startsWith(changed)).map((_) {});

  void _changed(String establishmentId) =>
      _changes.add(agendaTopic(establishmentId));

  // ---- reads ---------------------------------------------------------------

  @override
  Future<Object?> getSalonAgenda({
    required String establishmentId,
    required String from,
    required int days,
    String? staffMemberId,
  }) async {
    _seed();
    final viewer = _viewerOf(establishmentId);
    final own = viewer.$2;
    if (own != null && staffMemberId != null && staffMemberId != own) {
      throw const PostgrestException(message: 'forbidden', code: '42501');
    }
    final onlyStaff = own ?? staffMemberId;
    final first = _parseDay(from);
    final dayList = [for (var i = 0; i < days; i++) first.plusDays(i)];
    final start = dayList.first.utc;
    final end = dayList.last.plusDays(1).utc;
    bool inRange(DateTime instant) =>
        !instant.isBefore(start) && instant.isBefore(end);
    bool forStaff(String id) => onlyStaff == null || id == onlyStaff;

    final entries = <Map<String, Object?>>[];
    for (final appointment in _appointments.values) {
      if (appointment.establishmentId != establishmentId) continue;
      for (final item in appointment.items) {
        if (!forStaff(item.staffMemberId) || !inRange(item.startsAt)) continue;
        entries.add({
          'type': 'appointment',
          'appointment_id': appointment.id,
          'item_id': item.id,
          'staff_member_id': item.staffMemberId,
          'starts_at': item.startsAt.toIso8601String(),
          'ends_at': item.endsAt.toIso8601String(),
          'service_name': item.serviceName,
          'variant_name': null,
          'addon_names': <String>[],
          'client': appointment.accountDeleted
              ? {'name': null, 'whatsapp_e164': null}
              : {
                  'name': appointment.clientName,
                  'whatsapp_e164': appointment.whatsapp,
                  'has_app': appointment.hasApp,
                },
          'status': appointment.status,
          'attendance': appointment.attendance,
          'note': appointment.note,
          'flags': _flagsOf(appointment),
          'client_id': appointment.clientId,
          'source': appointment.bySalon ? 'establishment' : 'app',
          'fit_in': appointment.fitIn,
        });
        if (!appointment.cancelled && appointment.status != 'no_show') {
          entries.add({
            'type': 'buffer',
            'appointment_id': appointment.id,
            'staff_member_id': item.staffMemberId,
            'starts_at': item.endsAt.toIso8601String(),
            'ends_at': item.endsAt.add(_buffer).toIso8601String(),
          });
        }
      }
    }
    for (final block in _blocks.values) {
      if (block.establishmentId != establishmentId || !block.active) continue;
      if (!forStaff(block.staffMemberId) || !inRange(block.startsAt)) continue;
      entries.add({
        'type': block.timeOffKind == null ? 'block' : 'time_off',
        if (block.timeOffKind == null) 'block_id': block.id,
        'staff_member_id': block.staffMemberId,
        'starts_at': block.startsAt.toIso8601String(),
        'ends_at': block.endsAt.toIso8601String(),
        if (block.timeOffKind == null) 'note': block.note,
        if (block.timeOffKind != null) 'label': block.timeOffKind,
      });
    }
    // The same professional booked in another salon: only "busy".
    if (establishmentId == DemoIds.belaFlor && forStaff(DemoIds.carla)) {
      final busy = _at(_today, 11);
      if (inRange(busy)) {
        entries.add({
          'type': 'busy_elsewhere',
          'staff_member_id': DemoIds.carla,
          'starts_at': busy.toIso8601String(),
          'ends_at': busy.add(const Duration(minutes: 90)).toIso8601String(),
        });
      }
    }

    final unclosed = [
      for (final appointment in _appointments.values)
        if (appointment.establishmentId == establishmentId &&
            _isUnclosed(appointment) &&
            appointment.items.any((item) => forStaff(item.staffMemberId)))
          {
            'appointment_id': appointment.id,
            'starts_at': appointment.startsAt.toIso8601String(),
            'staff_member_ids': [
              for (final item in appointment.items) item.staffMemberId,
            ],
          },
    ];

    return {
      'establishment': {
        'id': establishmentId,
        'name': _salonNames[establishmentId] ?? '',
        'timezone': _zone.name,
        'status': establishmentId == DemoIds.primavera ? 'closed' : 'approved',
      },
      'viewer': {'role': viewer.$1, 'staff_member_id': own},
      'staff': [
        for (final (id, name, order) in _staff)
          if (forStaff(id))
            {
              'id': id,
              'display_name': name,
              'active': true,
              'sort_order': order,
              'photo_path': null,
            },
      ],
      'days': [
        for (final day in dayList)
          {
            'date': _iso(day),
            'open': _opens(day),
            'work': [
              if (_opens(day))
                for (final (id, _, order) in _staff)
                  if (forStaff(id))
                    {
                      'staff_member_id': id,
                      'starts_at': _at(day, 9).toIso8601String(),
                      'ends_at': _at(
                        day,
                        order > 2 ? 17 : 18,
                      ).toIso8601String(),
                    },
            ],
          },
      ],
      'entries': entries,
      'unclosed': unclosed,
    };
  }

  @override
  Future<Object?> getSalonAppointment(String appointmentId) async {
    _seed();
    final appointment = _appointments[appointmentId];
    if (appointment == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    final (role, own) = _viewerOf(appointment.establishmentId);
    if (own != null &&
        !appointment.items.any((item) => item.staffMemberId == own)) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    final open = !appointment.cancelled && !appointment.closed;
    final started = !_now.isBefore(appointment.startsAt);
    final readOnly = appointment.establishmentId == DemoIds.primavera;
    return {
      'appointment': {
        'id': appointment.id,
        'establishment_id': appointment.establishmentId,
        'timezone': _zone.name,
        'starts_at': appointment.startsAt.toIso8601String(),
        'ends_at': appointment.endsAt.toIso8601String(),
        'status': appointment.status,
        'attendance': appointment.attendance,
        'note': appointment.note,
        'client_reason': null,
        'flags': _flagsOf(appointment),
        'client': appointment.accountDeleted
            ? {'name': null, 'whatsapp_e164': null}
            : {
                'name': appointment.clientName,
                'whatsapp_e164': appointment.whatsapp,
                'has_app': appointment.hasApp,
              },
        'client_id': appointment.clientId,
        'source': appointment.bySalon ? 'establishment' : 'app',
        'fit_in': appointment.fitIn,
        'booked_by_name': appointment.bookedByName,
        'staff_note': appointment.staffNote,
      },
      'items': [
        for (final item in appointment.items)
          if (own == null || item.staffMemberId == own)
            {
              'id': item.id,
              'service_id': _serviceIds[item.serviceName],
              'service_name': item.serviceName,
              'variant_name': null,
              'addon_names': <String>[],
              'staff_member_id': item.staffMemberId,
              'staff_display_name': _staffName(item.staffMemberId),
              'starts_at': item.startsAt.toIso8601String(),
              'ends_at': item.endsAt.toIso8601String(),
              'buffer_minutes': _buffer.inMinutes,
            },
      ],
      'history': [
        for (final line in _history)
          if (line.appointmentId == appointment.id)
            {
              'at': line.at.toIso8601String(),
              'actor_role': line.actorRole,
              'actor_name': line.actorName,
              'action': line.action,
              'late': line.late,
              'reason': role == 'professional' ? null : line.reason,
            },
      ],
      'actions': {
        'can_cancel': !readOnly && open && !started,
        'can_complete': !readOnly && open && started,
        'can_mark_no_show':
            !readOnly &&
            open &&
            !_now.isBefore(appointment.startsAt.add(_tolerance)),
        'can_correct':
            !readOnly &&
            appointment.closed &&
            role != 'professional' &&
            _now.isBefore(appointment.startsAt.add(const Duration(days: 7))),
        'can_reschedule': !readOnly && open && !started,
        'can_open_record': appointment.clientId != null,
      },
    };
  }

  // ---- booking by the salon (spec 008) --------------------------------------

  /// The busy intervals of [staffMemberId] in [establishmentId] between
  /// [from] and [to], with what is there: appointments (with the client's
  /// name), blocks and the cleaning after each service. [except] leaves an
  /// appointment out (the one being rescheduled).
  List<({DateTime startsAt, DateTime endsAt, String kind, String? client})>
  busyOf(
    String establishmentId,
    String staffMemberId,
    DateTime from,
    DateTime to, {
    String? except,
  }) {
    _seed();
    bool overlaps(DateTime a, DateTime b) => a.isBefore(to) && b.isAfter(from);
    return [
      for (final appointment in _appointments.values)
        if (appointment.establishmentId == establishmentId &&
            appointment.id != except &&
            !appointment.cancelled &&
            appointment.status != 'no_show')
          for (final item in appointment.items)
            if (item.staffMemberId == staffMemberId &&
                overlaps(item.startsAt, item.endsAt.add(_buffer)))
              (
                startsAt: item.startsAt,
                endsAt: item.endsAt.add(_buffer),
                kind: 'appointment',
                client: appointment.clientName,
              ),
      for (final block in _blocks.values)
        if (block.establishmentId == establishmentId &&
            block.active &&
            block.staffMemberId == staffMemberId &&
            overlaps(block.startsAt, block.endsAt))
          (
            startsAt: block.startsAt,
            endsAt: block.endsAt,
            kind: block.timeOffKind == null ? 'block' : 'time_off',
            client: null,
          ),
    ];
  }

  /// Whether the salon opens on the day of [instant] and the working hours
  /// of [staffMemberId] that day (09:00 to 18:00, or 17:00 for the third
  /// and fourth professionals), in the salon's zone.
  ({bool open, DateTime startsAt, DateTime endsAt}) workOf(
    String staffMemberId,
    DateTime instant,
  ) {
    final local = ZonedDateTime.fromUtc(instant, _zone).startOfDay();
    final order = [
      for (final (id, _, order) in _staff)
        if (id == staffMemberId) order,
    ].firstOrNull;
    return (
      open: _opens(local),
      startsAt: _at(local, 9),
      endsAt: _at(local, (order ?? 1) > 2 ? 17 : 18),
    );
  }

  /// Books for a client in the agenda of the demonstration, as
  /// `book_appointment_by_establishment` and `fit_in_appointment` do once
  /// every rule passed; answers the detail.
  Future<Object?> bookBySalon({
    required String establishmentId,
    required String clientId,
    required String clientName,
    required String whatsapp,
    required bool hasApp,
    required List<({String staffMemberId, String serviceName, int minutes})>
    services,
    required DateTime startsAt,
    required bool fitIn,
    required bool outsideSchedule,
    String? staffNote,
  }) async {
    _seed();
    final id = _id('a0000000');
    final items = <_Item>[];
    var at = startsAt;
    for (final service in services) {
      final ends = at.add(Duration(minutes: service.minutes));
      items.add(
        _Item(
          id: _id('17e30000'),
          staffMemberId: service.staffMemberId,
          serviceName: service.serviceName,
          startsAt: at,
          endsAt: ends,
        ),
      );
      at = ends;
    }
    _appointments[id] = _Appointment(
      id: id,
      establishmentId: establishmentId,
      clientName: clientName,
      whatsapp: whatsapp,
      items: items,
      status: 'confirmed',
      attendance: 'not_requested',
      outsideSchedule: outsideSchedule,
      clientId: clientId,
      hasApp: hasApp,
      bySalon: true,
      fitIn: fitIn,
      bookedByName: 'Minha conta',
      staffNote: staffNote == null || staffNote.isEmpty ? null : staffNote,
    );
    _history.add(
      _History(
        appointmentId: id,
        at: _now,
        actorRole: _viewerOf(establishmentId).$1,
        actorName: 'Minha conta',
        action: fitIn
            ? 'appointment.fit_in'
            : 'appointment.booked_by_establishment',
      ),
    );
    _changed(establishmentId);
    return await getSalonAppointment(id);
  }

  /// The name of the professional [staffMemberId] of the demonstration.
  String staffNameOf(String staffMemberId) => _staffName(staffMemberId);

  /// The services of the appointment [appointmentId] for the reschedule:
  /// each one with its professional and length; null when unknown.
  List<
    ({String itemId, String staffMemberId, String serviceName, int minutes})
  >?
  servicesOf(String appointmentId) {
    _seed();
    final appointment = _appointments[appointmentId];
    if (appointment == null) return null;
    return [
      for (final item in appointment.items)
        (
          itemId: item.id,
          staffMemberId: item.staffMemberId,
          serviceName: item.serviceName,
          minutes: item.endsAt.difference(item.startsAt).inMinutes,
        ),
    ];
  }

  /// The establishment, the start, the situation and whether it began.
  ({String establishmentId, DateTime startsAt, bool open})? appointmentState(
    String appointmentId,
  ) {
    _seed();
    final appointment = _appointments[appointmentId];
    if (appointment == null) return null;
    return (
      establishmentId: appointment.establishmentId,
      startsAt: appointment.startsAt,
      open:
          !appointment.cancelled &&
          !appointment.closed &&
          _now.isBefore(appointment.startsAt),
    );
  }

  /// Moves the appointment [appointmentId] to [startsAt], with the
  /// professional of each service in [staffByItem], as
  /// `reschedule_appointment_by_establishment` does once every rule passed;
  /// answers the detail.
  Future<Object?> rescheduleBySalon({
    required String appointmentId,
    required DateTime startsAt,
    required Map<String, String> staffByItem,
    required bool fitIn,
  }) async {
    _seed();
    final appointment = _appointments[appointmentId]!;
    var at = startsAt;
    appointment.items = [
      for (final item in appointment.items)
        () {
          final length = item.endsAt.difference(item.startsAt);
          final moved = _Item(
            id: item.id,
            staffMemberId: staffByItem[item.id] ?? item.staffMemberId,
            serviceName: item.serviceName,
            startsAt: at,
            endsAt: at.add(length),
          );
          at = moved.endsAt;
          return moved;
        }(),
    ];
    appointment.fitIn = appointment.fitIn || fitIn;
    _history.add(
      _History(
        appointmentId: appointmentId,
        at: _now,
        actorRole: _viewerOf(appointment.establishmentId).$1,
        actorName: 'Minha conta',
        action: 'appointment.rescheduled_by_establishment',
      ),
    );
    _changed(appointment.establishmentId);
    return await getSalonAppointment(appointmentId);
  }

  // ---- actions -------------------------------------------------------------

  @override
  Future<Object?> blockAgendaTime({
    required String establishmentId,
    required String staffMemberId,
    required DateTime startsAt,
    required DateTime endsAt,
    String? note,
  }) async {
    _seed();
    _refuseIfReadOnly(establishmentId);
    final own = _viewerOf(establishmentId).$2;
    if (own != null && own != staffMemberId) {
      throw const PostgrestException(message: 'forbidden', code: '42501');
    }
    if (!endsAt.isAfter(startsAt) ||
        endsAt.difference(startsAt) > const Duration(hours: 24)) {
      throw _refusal('invalid_period');
    }
    if (startsAt.isBefore(_now)) throw _refusal('block_in_past');
    if ((note?.length ?? 0) > 300) throw _refusal('reason_too_long');
    final conflicts = <Map<String, Object?>>[];
    bool overlaps(DateTime a, DateTime b) =>
        a.isBefore(endsAt) && b.isAfter(startsAt);
    for (final appointment in _appointments.values) {
      if (appointment.cancelled || appointment.status == 'no_show') continue;
      for (final item in appointment.items) {
        if (item.staffMemberId != staffMemberId) continue;
        if (!overlaps(item.startsAt, item.endsAt.add(_buffer))) continue;
        conflicts.add({
          'starts_at': item.startsAt.toIso8601String(),
          'ends_at': item.endsAt.toIso8601String(),
          'kind': 'appointment',
          if (appointment.establishmentId == establishmentId)
            'client_name': appointment.clientName,
        });
      }
    }
    for (final block in _blocks.values) {
      if (!block.active || block.staffMemberId != staffMemberId) continue;
      if (!overlaps(block.startsAt, block.endsAt)) continue;
      conflicts.add({
        'starts_at': block.startsAt.toIso8601String(),
        'ends_at': block.endsAt.toIso8601String(),
        'kind': block.timeOffKind == null ? 'block' : 'time_off',
      });
    }
    if (conflicts.isNotEmpty) {
      throw PostgrestException(
        message: 'agenda_conflict',
        code: 'P0001',
        details: jsonEncode(conflicts),
      );
    }
    final id = _id('b10c0000');
    _blocks[id] = _Block(
      id: id,
      establishmentId: establishmentId,
      staffMemberId: staffMemberId,
      startsAt: startsAt,
      endsAt: endsAt,
      note: note,
    );
    _changed(establishmentId);
    return id;
  }

  @override
  Future<void> releaseAgendaBlock(String blockId) async {
    final block = _blocks[blockId];
    if (block == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    _refuseIfReadOnly(block.establishmentId);
    if (!block.active) return;
    block.active = false;
    _changed(block.establishmentId);
  }

  @override
  Future<Object?> cancelAppointmentByEstablishment(
    String appointmentId,
    String reason,
  ) async {
    final appointment = _appointmentFor(appointmentId);
    final clean = reason.trim();
    if (clean.isEmpty) throw _refusal('reason_required');
    if (clean.length > 300) throw _refusal('reason_too_long');
    if (appointment.status == 'cancelled_by_establishment') {
      return {'status': appointment.status};
    }
    if (appointment.cancelled ||
        appointment.closed ||
        !_now.isBefore(appointment.startsAt)) {
      throw _refusal('invalid_appointment_status');
    }
    appointment.status = 'cancelled_by_establishment';
    _record(appointment, 'appointment.cancelled_by_establishment', clean);
    _changed(appointment.establishmentId);
    return {'status': appointment.status};
  }

  @override
  Future<Object?> closeAppointment(String appointmentId, String outcome) async {
    final appointment = _appointmentFor(appointmentId);
    final role = _viewerOf(appointment.establishmentId).$1;
    if (appointment.cancelled) throw _refusal('invalid_appointment_status');
    if (_now.isBefore(appointment.startsAt)) {
      throw _refusal('appointment_not_started');
    }
    if (outcome == 'no_show' &&
        _now.isBefore(appointment.startsAt.add(_tolerance))) {
      throw _refusal('no_show_too_early');
    }
    if (appointment.closed) {
      if (role == 'professional') {
        throw const PostgrestException(message: 'forbidden', code: '42501');
      }
      if (!_now.isBefore(appointment.startsAt.add(const Duration(days: 7)))) {
        throw _refusal('correction_window_passed');
      }
    }
    final wasClosed = appointment.closed;
    appointment
      ..status = outcome
      ..autoClosed = false;
    _record(
      appointment,
      wasClosed ? 'appointment.corrected' : 'appointment.$outcome',
      null,
    );
    _changed(appointment.establishmentId);
    return {'status': appointment.status};
  }

  // ---- helpers -------------------------------------------------------------

  /// The role and the professional record of the demonstration account in
  /// each salon (the same as `list_my_establishments` of the demonstration).
  (String, String?) _viewerOf(String establishmentId) =>
      switch (establishmentId) {
        DemoIds.belaFlor => ('owner', null),
        DemoIds.dalia => ('professional', DemoIds.bianca),
        DemoIds.primavera => ('manager', null),
        DemoIds.irisInvitation => ('professional', DemoIds.carla),
        _ => throw const PostgrestException(
          message: 'not_found',
          code: 'P0002',
        ),
      };

  void _refuseIfReadOnly(String establishmentId) {
    if (establishmentId == DemoIds.primavera) {
      throw _refusal('establishment_unavailable');
    }
  }

  _Appointment _appointmentFor(String appointmentId) {
    _seed();
    final appointment = _appointments[appointmentId];
    if (appointment == null) {
      throw const PostgrestException(message: 'not_found', code: 'P0002');
    }
    _refuseIfReadOnly(appointment.establishmentId);
    return appointment;
  }

  static PostgrestException _refusal(String code) =>
      PostgrestException(message: code, code: 'P0001');

  void _record(_Appointment appointment, String action, String? reason) {
    final role = _viewerOf(appointment.establishmentId).$1;
    _history.add(
      _History(
        appointmentId: appointment.id,
        at: _now,
        actorRole: role,
        actorName: 'Marina Alves',
        action: action,
        reason: reason,
      ),
    );
  }

  /// The open appointments of [establishmentId] that have not started, in
  /// the shape of `list_flagged_appointments` without the marks: what the
  /// demonstration of "Para decidir" (spec 009, NGW-17) marks.
  List<Map<String, Object?>> openFutureAppointments(String establishmentId) {
    _seed();
    final open = [
      for (final appointment in _appointments.values)
        if (appointment.establishmentId == establishmentId &&
            !appointment.cancelled &&
            !appointment.closed &&
            _now.isBefore(appointment.startsAt))
          appointment,
    ]..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return [
      for (final appointment in open)
        {
          'appointment_id': appointment.id,
          'starts_at': appointment.startsAt.toIso8601String(),
          'ends_at': appointment.endsAt.toIso8601String(),
          'client_label': appointment.clientName,
          'staff': [
            for (final id in {
              for (final item in appointment.items) item.staffMemberId,
            })
              {'id': id, 'display_name': _staffName(id)},
          ],
          'services': [for (final item in appointment.items) item.serviceName],
        },
    ];
  }

  bool _isUnclosed(_Appointment appointment) =>
      (appointment.status == 'confirmed' ||
          appointment.status == 'attendance_confirmed') &&
      !_now.isBefore(appointment.endsAt);

  List<String> _flagsOf(_Appointment appointment) => [
    if (_isUnclosed(appointment)) 'unclosed',
    if (appointment.lateCancel) 'late_cancel',
    if (appointment.lateReschedule) 'late_reschedule',
    if (appointment.outsideSchedule) 'outside_schedule',
    if (appointment.autoClosed) 'auto_closed',
    if (appointment.accountDeleted) 'account_deleted',
  ];

  String _staffName(String id) {
    for (final (staffId, name, _) in _staff) {
      if (staffId == id) return name;
    }
    return '';
  }

  ZonedDateTime _parseDay(String iso) {
    final parts = iso.split('-').map(int.parse).toList();
    return ZonedDateTime.local(_zone, parts[0], parts[1], parts[2]);
  }

  static String _iso(ZonedDateTime day) =>
      '${day.year.toString().padLeft(4, '0')}-'
      '${day.month.toString().padLeft(2, '0')}-'
      '${day.day.toString().padLeft(2, '0')}';

  /// Open from Tuesday to Saturday, as the salon of the boards.
  static bool _opens(ZonedDateTime day) =>
      day.weekday != DateTime.sunday && day.weekday != DateTime.monday;

  void _seed() {
    if (_seeded) return;
    _seeded = true;
    final today = _today;
    void add(
      ZonedDateTime day,
      String staff,
      int hour,
      int minute,
      int minutes,
      String client,
      String service, {
      String status = 'confirmed',
      String attendance = 'not_requested',
      String? note,
      String establishmentId = DemoIds.belaFlor,
      bool lateCancel = false,
      bool lateReschedule = false,
      bool outsideSchedule = false,
      List<(String, String, int)> more = const [],
    }) {
      final id = _id('a0000000');
      final starts = _at(day, hour, minute);
      final items = <_Item>[
        _Item(
          id: _id('17e30000'),
          staffMemberId: staff,
          serviceName: service,
          startsAt: starts,
          endsAt: starts.add(Duration(minutes: minutes)),
        ),
      ];
      for (final (otherStaff, otherService, otherMinutes) in more) {
        final previous = items.last.endsAt;
        items.add(
          _Item(
            id: _id('17e30000'),
            staffMemberId: otherStaff,
            serviceName: otherService,
            startsAt: previous,
            endsAt: previous.add(Duration(minutes: otherMinutes)),
          ),
        );
      }
      _appointments[id] = _Appointment(
        id: id,
        establishmentId: establishmentId,
        clientName: client,
        whatsapp: '+5543999990000',
        items: items,
        status: status,
        attendance: attendance,
        note: note,
        lateCancel: lateCancel,
        lateReschedule: lateReschedule,
        outsideSchedule: outsideSchedule,
      );
      _history.add(
        _History(
          appointmentId: id,
          at: starts.subtract(const Duration(days: 6, hours: 4)),
          actorRole: 'client',
          actorName: client.split(' ').first,
          action: 'appointment.booked',
        ),
      );
      if (attendance == 'confirmed') {
        _history.add(
          _History(
            appointmentId: id,
            at: starts.subtract(const Duration(hours: 6)),
            actorRole: 'client',
            actorName: client.split(' ').first,
            action: 'appointment.attendance_confirmed',
          ),
        );
      }
      if (lateReschedule) {
        _history.add(
          _History(
            appointmentId: id,
            at: starts.subtract(const Duration(days: 2, hours: 2)),
            actorRole: 'client',
            actorName: client.split(' ').first,
            action: 'appointment.rescheduled',
            late: true,
          ),
        );
      }
    }

    // Today, as the board of the day.
    add(
      today,
      DemoIds.anaPaula,
      9,
      0,
      60,
      'Fernanda Lima',
      'Escova',
      status: 'completed',
    );
    add(today, DemoIds.anaPaula, 10, 0, 90, 'Paula Ramos', 'Coloração');
    add(
      today,
      DemoIds.anaPaula,
      13,
      0,
      60,
      'Camila Rocha',
      'Corte e escova',
      status: 'completed',
    );
    add(
      today,
      DemoIds.anaPaula,
      15,
      0,
      45,
      'Maria Souza',
      'Escova modelada',
      attendance: 'confirmed',
      lateReschedule: true,
      note: 'Tenho alergia a amônia. Se puder, use os produtos sem cheiro.',
      more: const [(DemoIds.bianca, 'Manicure em gel', 45)],
    );
    add(
      today,
      DemoIds.anaPaula,
      17,
      0,
      60,
      'Beatriz Costa',
      'Escova',
      attendance: 'no_answer',
    );
    add(
      today,
      DemoIds.bianca,
      9,
      0,
      60,
      'Luana Martins',
      'Manicure',
      status: 'completed',
    );
    add(
      today,
      DemoIds.bianca,
      10,
      0,
      60,
      'Renata Alves',
      'Pé e mão',
      status: 'no_show',
    );
    add(
      today,
      DemoIds.bianca,
      11,
      0,
      60,
      'Júlia Prado',
      'Esmaltação',
      status: 'cancelled_by_client',
      lateCancel: true,
    );
    add(
      today,
      DemoIds.bianca,
      14,
      0,
      60,
      'Aline Duarte',
      'Alongamento',
      attendance: 'confirmed',
    );
    add(today, DemoIds.bianca, 17, 0, 60, 'Sônia Mendes', 'Esmaltação');
    add(
      today,
      DemoIds.carla,
      9,
      30,
      60,
      'Débora Nunes',
      'Design de sobrancelhas',
      status: 'completed',
    );
    add(
      today,
      DemoIds.carla,
      14,
      30,
      60,
      'Gabriela Reis',
      'Lash lifting',
      outsideSchedule: true,
    );
    add(
      today,
      DemoIds.carla,
      16,
      0,
      60,
      'Patrícia Gomes',
      'Lash lifting',
      attendance: 'confirmed',
    );
    _blocks['b10c0000-seed-0001'] = _Block(
      id: 'b10c0000-seed-0001',
      establishmentId: DemoIds.belaFlor,
      staffMemberId: DemoIds.anaPaula,
      startsAt: _at(today, 12),
      endsAt: _at(today, 13),
      note: 'Curso on-line',
    );
    _blocks['b10c0000-seed-0002'] = _Block(
      id: 'b10c0000-seed-0002',
      establishmentId: DemoIds.belaFlor,
      staffMemberId: DemoIds.juliana,
      startsAt: _at(today, 0),
      endsAt: _at(today.plusDays(1), 0),
      timeOffKind: 'Folga',
    );

    // Yesterday, one left unclosed.
    final yesterday = today.plusDays(-1);
    if (_opens(yesterday)) {
      add(yesterday, DemoIds.bianca, 17, 0, 60, 'Tatiane Souza', 'Esmaltação');
    }

    // The rest of the week, lighter.
    const clients = [
      'Lívia Mendes',
      'Clara Batista',
      'Rita Santos',
      'Helena Prado',
      'Vera Campos',
      'Nina Araújo',
      'Joana Teles',
      'Íris Moura',
      'Lara Vieira',
      'Elisa Rocha',
      'Marta Gomes',
      'Diana Silva',
    ];
    const services = ['Escova', 'Corte', 'Manicure', 'Coloração'];
    var n = 0;
    for (var offset = -3; offset <= 6; offset++) {
      if (offset == 0 || offset == -1) continue;
      final day = today.plusDays(offset);
      if (!_opens(day)) continue;
      for (final (staff, _, order) in _staff) {
        for (var slot = 0; slot < 1 + (offset + order) % 4; slot++) {
          add(
            day,
            staff,
            9 + slot * 2,
            order.isEven ? 30 : 0,
            60,
            clients[n % clients.length],
            services[n % services.length],
            status: offset < -1 ? 'completed' : 'confirmed',
          );
          n++;
        }
      }
    }

    // The salon where the account is a professional, and the closed one.
    add(
      today,
      DemoIds.bianca,
      10,
      0,
      60,
      'Olga Martins',
      'Manicure',
      establishmentId: DemoIds.dalia,
    );
    add(
      today,
      DemoIds.bianca,
      15,
      0,
      60,
      'Kátia Borges',
      'Pé e mão',
      establishmentId: DemoIds.dalia,
    );
    add(
      today.plusDays(-2),
      DemoIds.anaPaula,
      10,
      0,
      60,
      'Sara Nunes',
      'Escova',
      establishmentId: DemoIds.primavera,
      status: 'completed',
    );
  }

  /// Stops the signals; for tests.
  Future<void> dispose() => _changes.close();
}

/// The services of the catalog of Studio Bela Flor (the demonstration of
/// spec 009) by name, for the `service_id` of the items of the detail; the
/// older names of the demonstration have none, as an old appointment.
const Map<String, String> _serviceIds = {
  'Escova modelada': DemoIds.escova,
  'Corte feminino': DemoIds.corte,
  'Coloração': DemoIds.coloracao,
  'Progressiva': DemoIds.progressiva,
  'Hidratação profunda': DemoIds.hidratacao,
  'Manicure em gel': DemoIds.manicure,
  'Alongamento em gel': DemoIds.alongamento,
};

class _Item {
  _Item({
    required this.id,
    required this.staffMemberId,
    required this.serviceName,
    required this.startsAt,
    required this.endsAt,
  });

  final String id;
  final String staffMemberId;
  final String serviceName;
  final DateTime startsAt;
  final DateTime endsAt;
}

class _Appointment {
  _Appointment({
    required this.id,
    required this.establishmentId,
    required this.clientName,
    required this.whatsapp,
    required this.items,
    required this.status,
    required this.attendance,
    this.note,
    this.lateCancel = false,
    this.lateReschedule = false,
    this.outsideSchedule = false,
    this.clientId,
    this.hasApp = true,
    this.bySalon = false,
    this.fitIn = false,
    this.bookedByName,
    this.staffNote,
  });

  final String id;
  final String establishmentId;
  final String clientName;
  final String whatsapp;
  List<_Item> items;

  // Spec 008: the record, the origin and the note for the team.
  final String? clientId;
  final bool hasApp;
  final bool bySalon;
  bool fitIn;
  final String? bookedByName;
  final String? staffNote;
  String status;
  final String attendance;
  final String? note;
  final bool lateCancel;
  final bool lateReschedule;
  final bool outsideSchedule;
  bool autoClosed = false;
  final bool accountDeleted = false;

  DateTime get startsAt => items.first.startsAt;
  DateTime get endsAt => items.last.endsAt;
  bool get cancelled => status.startsWith('cancelled');
  bool get closed => status == 'completed' || status == 'no_show';
}

class _Block {
  _Block({
    required this.id,
    required this.establishmentId,
    required this.staffMemberId,
    required this.startsAt,
    required this.endsAt,
    this.note,
    this.timeOffKind,
  });

  final String id;
  final String establishmentId;
  final String staffMemberId;
  final DateTime startsAt;
  final DateTime endsAt;
  final String? note;
  final String? timeOffKind;
  bool active = true;
}

class _History {
  const _History({
    required this.appointmentId,
    required this.at,
    required this.actorRole,
    required this.action,
    this.actorName,
    this.late = false,
    this.reason,
  });

  final String appointmentId;
  final DateTime at;
  final String actorRole;
  final String? actorName;
  final String action;
  final bool late;
  final String? reason;
}
