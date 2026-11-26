import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'calendar_event.freezed.dart';

/// An appointment as the new-event screen of the phone receives it (spec
/// 005, FR-071). Horélia hands it over once and never reads it again.
@freezed
abstract class CalendarEvent with _$CalendarEvent {
  const factory CalendarEvent({
    /// The services and the place: "Escova modelada · Studio Bela Flor".
    required String title,

    /// When it starts and ends, in the time zone of the place.
    required ZonedDateTime start,
    required ZonedDateTime end,

    /// The address, when it may be shown; null leaves it out.
    String? location,
  }) = _CalendarEvent;
}
