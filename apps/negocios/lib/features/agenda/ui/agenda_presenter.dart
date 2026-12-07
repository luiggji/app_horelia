import 'package:flutter/widgets.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// How the agenda turns its entries into the pieces of `horelia_ui`: the
/// words, the marks and what screen readers read. Only presentation; every
/// decision came from the server.
class AgendaPresenter {
  AgendaPresenter(this.l10n, this.agenda);

  final AppLocalizations l10n;
  final SalonAgenda agenda;

  EstablishmentTimeZone get zone => agenda.zone;

  String time(DateTime instant) => formatInstant(instant, zone);

  String staffName(String id) {
    for (final staff in agenda.staff) {
      if (staff.id == id) return staff.displayName;
    }
    return '';
  }

  String clientName(AgendaClient client) => client.name ?? l10n.clientDeleted;

  String serviceLabel(AppointmentEntry entry) =>
      [entry.serviceName, ?entry.variantName, ...entry.addonNames].join(' · ');

  String timeOffLabel(TimeOffKind kind) => switch (kind) {
    TimeOffKind.dayOff => l10n.timeOffDayOff,
    TimeOffKind.vacation => l10n.timeOffVacation,
    TimeOffKind.absence => l10n.timeOffAbsence,
  };

  String markLabel(AppointmentFlag flag) => switch (flag) {
    AppointmentFlag.unclosed => l10n.markUnclosed,
    AppointmentFlag.outsideSchedule => l10n.markOutsideSchedule,
    AppointmentFlag.staffInactive => l10n.markStaffInactive,
    AppointmentFlag.serviceUnavailable => l10n.markServiceUnavailable,
    AppointmentFlag.staffServiceRemoved => l10n.markStaffServiceRemoved,
    AppointmentFlag.lateCancel => l10n.markLateCancel,
    AppointmentFlag.lateReschedule => l10n.markLateReschedule,
    AppointmentFlag.autoClosed => l10n.markAutoClosed,
    AppointmentFlag.accountDeleted => l10n.markAccountDeleted,
  };

  /// The marks of a piece: what the salon decides first, then what
  /// happened; "Faltou" for a no-show.
  List<HAgendaMark> marks(
    Set<AppointmentFlag> flags,
    AppointmentStatus status,
  ) {
    final ordered = [...flags]
      ..sort((a, b) {
        if (a.needsAttention != b.needsAttention) {
          return a.needsAttention ? -1 : 1;
        }
        return a.index.compareTo(b.index);
      });
    return [
      for (final flag in ordered)
        // The client of a deleted account already reads "Conta excluída".
        if (flag != AppointmentFlag.accountDeleted)
          HAgendaMark(markLabel(flag), attention: flag.needsAttention),
      if (status == AppointmentStatus.noShow) HAgendaMark(l10n.markNoShow),
    ];
  }

  /// The marks of an appointment: [marks], then, since spec 008, "Sem
  /// app" for a record without the app, and "Encaixe" for a fit-in or
  /// "Pelo salão" for anything else the salon booked.
  List<HAgendaMark> entryMarks(AppointmentEntry entry) => [
    ...marks(entry.flags, entry.status),
    if (!entry.hasApp && entry.client.name != null)
      HAgendaMark(l10n.clientNoApp),
    if (entry.fitIn)
      HAgendaMark(l10n.agendaFitIn)
    else if (entry.source == BookingSource.establishment)
      HAgendaMark(l10n.agendaBySalon),
  ];

  HAgendaEntryKind kindOf(AppointmentEntry entry) => switch (entry.status) {
    AppointmentStatus.completed => HAgendaEntryKind.attended,
    AppointmentStatus.noShow => HAgendaEntryKind.noShow,
    AppointmentStatus.cancelledByClient ||
    AppointmentStatus.cancelledByEstablishment => HAgendaEntryKind.cancelled,
    _ when entry.flags.contains(AppointmentFlag.unclosed) =>
      HAgendaEntryKind.unclosed,
    _ => HAgendaEntryKind.booked,
  };

  HAgendaAttendance attendanceOf(AppointmentEntry entry) {
    if (!entry.status.isOpen) return HAgendaAttendance.none;
    return switch (entry.attendance) {
      Attendance.confirmed => HAgendaAttendance.confirmed,
      Attendance.noAnswer => HAgendaAttendance.noAnswer,
      Attendance.notRequested => HAgendaAttendance.none,
    };
  }

  String statusLabel(AppointmentStatus status) => switch (status) {
    AppointmentStatus.confirmed ||
    AppointmentStatus.attendanceConfirmed => l10n.statusConfirmed,
    AppointmentStatus.completed => l10n.statusCompleted,
    AppointmentStatus.noShow => l10n.statusNoShow,
    AppointmentStatus.cancelledByClient => l10n.statusCancelledByClient,
    AppointmentStatus.cancelledByEstablishment =>
      l10n.statusCancelledByEstablishment,
  };

  /// "15:00 a 15:45, Maria Souza, Escova modelada com Ana Paula, presença
  /// confirmada, Sem fechar".
  String appointmentSemantics(AppointmentEntry entry) {
    final extra = <String>[
      switch (attendanceOf(entry)) {
        HAgendaAttendance.confirmed => l10n.attendanceConfirmed,
        HAgendaAttendance.noAnswer => l10n.attendanceNoAnswer,
        HAgendaAttendance.none => '',
      },
      if (entry.status.isCancelled) statusLabel(entry.status),
      for (final mark in entryMarks(entry)) mark.label,
    ].where((text) => text.isNotEmpty);
    return l10n.entrySemantic(
      time(entry.startsAt),
      time(entry.endsAt),
      clientName(entry.client),
      serviceLabel(entry),
      staffName(entry.staffMemberId),
      extra.map((text) => ', ${text.toLowerCase()}').join(),
    );
  }

  /// The piece of [entry]. [selectedAppointmentId] marks every piece of
  /// the appointment whose detail is open.
  HAgendaEntry entryWidget(
    AgendaEntry entry, {
    String? selectedAppointmentId,
    void Function(AppointmentEntry entry)? onAppointment,
    void Function(BlockEntry entry)? onBlock,
    bool inList = false,
    Color? salonColor,
  }) {
    final start = time(entry.startsAt);
    final end = time(entry.endsAt);
    return switch (entry) {
      AppointmentEntry() => HAgendaEntry(
        key: ValueKey('entry-${entry.itemId}'),
        kind: kindOf(entry),
        title: clientName(entry.client),
        detail: l10n.entryDetail(start, serviceLabel(entry)),
        marks: entryMarks(entry),
        attendance: attendanceOf(entry),
        salonColor: salonColor,
        selected: entry.appointmentId == selectedAppointmentId,
        inList: inList,
        onPressed: onAppointment == null ? null : () => onAppointment(entry),
        semanticLabel: appointmentSemantics(entry),
      ),
      BufferEntry() => HAgendaEntry(
        key: ValueKey('buffer-${entry.appointmentId}-${entry.startsAt}'),
        kind: HAgendaEntryKind.buffer,
        title: inList
            ? l10n.entryBufferWithMinutes(
                entry.endsAt.difference(entry.startsAt).inMinutes,
              )
            : l10n.entryBuffer,
        semanticLabel: l10n.bufferSemantic(start, end),
      ),
      BlockEntry() => HAgendaEntry(
        key: ValueKey('block-${entry.blockId}'),
        kind: HAgendaEntryKind.block,
        title: l10n.entryBlocked,
        detail: entry.note == null || entry.note!.isEmpty
            ? start
            : l10n.entryDetail(start, entry.note!),
        inList: inList,
        onPressed: onBlock == null ? null : () => onBlock(entry),
        semanticLabel: l10n.blockSemantic(
          start,
          end,
          entry.note == null ? '' : ', ${entry.note}',
        ),
      ),
      TimeOffEntry() => HAgendaEntry(
        key: ValueKey('time-off-${entry.staffMemberId}-${entry.startsAt}'),
        kind: HAgendaEntryKind.timeOff,
        title: timeOffLabel(entry.kind),
        detail: l10n.detailTimeRange(start, end),
        inList: inList,
        semanticLabel: l10n.timeOffSemantic(
          start,
          end,
          timeOffLabel(entry.kind),
        ),
      ),
      BusyElsewhereEntry() => HAgendaEntry(
        key: ValueKey('busy-${entry.staffMemberId}-${entry.startsAt}'),
        kind: HAgendaEntryKind.busyElsewhere,
        title: l10n.entryBusy,
        detail: l10n.entryBusyDetail(start),
        inList: inList,
        semanticLabel: l10n.busySemantic(start, end),
      ),
    };
  }

  /// The professionals shown: the one chosen, or all of them.
  List<AgendaStaff> staffShown(String? staffMemberId) => [
    for (final staff in agenda.staff)
      if (staffMemberId == null || staff.id == staffMemberId) staff,
  ];

  /// The time off that takes the whole working day of [staffMemberId] on
  /// [date], if any.
  TimeOffEntry? wholeDayOff(String staffMemberId, SalonDate date) {
    final day = dayOf(date);
    final work = day?.workOf(staffMemberId).toList() ?? const [];
    for (final entry in agenda.entries.whereType<TimeOffEntry>()) {
      if (entry.staffMemberId != staffMemberId) continue;
      final dayStart = date.startIn(zone);
      final dayEnd = date.plusDays(1).startIn(zone);
      final coversDay =
          !entry.startsAt.isAfter(dayStart) && !entry.endsAt.isBefore(dayEnd);
      final coversWork =
          work.isNotEmpty &&
          work.every(
            (interval) =>
                !entry.startsAt.isAfter(interval.startsAt) &&
                !entry.endsAt.isBefore(interval.endsAt),
          );
      if (coversDay || coversWork) return entry;
    }
    return null;
  }

  AgendaDay? dayOf(SalonDate date) {
    for (final day in agenda.days) {
      if (day.date == date) return day;
    }
    return null;
  }

  /// The appointments (not cancelled) of [staffMemberId] on [date].
  List<AppointmentEntry> appointmentsOf(String staffMemberId, SalonDate date) =>
      [
        for (final entry in agenda.entriesOf(staffMemberId, date))
          if (entry is AppointmentEntry && !entry.status.isCancelled) entry,
      ];

  /// "4,5" or "6".
  static String hours(Duration duration) {
    final half = (duration.inMinutes / 30).round() / 2;
    return half == half.roundToDouble()
        ? half.toStringAsFixed(0)
        : half.toStringAsFixed(1).replaceAll('.', ',');
  }
}
