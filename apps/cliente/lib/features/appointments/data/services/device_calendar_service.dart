import 'dart:io';

import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/foundation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/calendar_event.dart';

/// How the phone can show its new-event screen without asking for calendar
/// access (ADR-0032).
enum CalendarPlatform {
  /// Android: the insert intent of the calendar app.
  android,

  /// iOS 17 or newer: the event sheet of the system, outside the app.
  iosSheet,

  /// Anything else (iOS 16 or older, where the sheet needs calendar access;
  /// the web): it does not open.
  unsupported,
}

/// Opens the new-event screen of the phone (ADR-0032). It only wraps
/// `add_2_calendar`; the repository decides what each answer means.
abstract interface class DeviceCalendarService {
  /// How this phone can show it.
  CalendarPlatform get platform;

  /// Opens the screen with [event]. On Android, false when no app takes
  /// it; on iOS, false when she closed it without saving.
  Future<bool> open(CalendarEvent event);
}

/// [DeviceCalendarService] on `add_2_calendar`.
class Add2CalendarService implements DeviceCalendarService {
  const Add2CalendarService();

  @override
  CalendarPlatform get platform {
    if (kIsWeb) return CalendarPlatform.unsupported;
    if (Platform.isAndroid) return CalendarPlatform.android;
    if (Platform.isIOS) {
      return iosMajorVersion(Platform.operatingSystemVersion) >= 17
          ? CalendarPlatform.iosSheet
          : CalendarPlatform.unsupported;
    }
    return CalendarPlatform.unsupported;
  }

  @override
  Future<bool> open(CalendarEvent event) => Add2Calendar.addEvent2Cal(
    Event(
      title: event.title,
      location: event.location,
      startDate: event.start.utc,
      endDate: event.end.utc,
      timeZone: event.start.zone.name,
    ),
  );

  /// The major version in the text of the system ("Version 17.2 (Build
  /// 21C62)" or "17.2"); 0 when there is none.
  static int iosMajorVersion(String version) =>
      int.tryParse(RegExp(r'(\d+)').firstMatch(version)?.group(1) ?? '') ?? 0;
}
