import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'waitlist_item.freezed.dart';

/// A part of the day, for the free times and for the waitlist.
enum DayPart {
  /// Until noon.
  morning,

  /// From noon to 18:00.
  afternoon,

  /// From 18:00 on.
  evening;

  /// The part of the day [time] falls in.
  static DayPart of(ZonedDateTime time) => time.hour < 12
      ? morning
      : time.hour < 18
      ? afternoon
      : evening;
}

/// A day the client is waiting for a free time on (CLI-40, "Na lista de
/// espera").
@freezed
abstract class WaitlistItem with _$WaitlistItem {
  const factory WaitlistItem({
    required String id,
    required String placeName,
    required String serviceName,

    /// The day she wants, in the time zone of the place.
    required ZonedDateTime day,

    /// The parts of the day that work for her.
    required List<DayPart> periods,

    /// Who she is waiting for; null when anyone of the place will do.
    String? professionalName,
  }) = _WaitlistItem;
}
