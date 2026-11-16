import 'package:horelia_core/src/failures/app_failure.dart';
import 'package:horelia_core/src/result/result.dart';
import 'package:meta/meta.dart';
import 'package:timezone/data/latest_10y.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The IANA time zone of an establishment, such as `America/Sao_Paulo`.
///
/// Agenda rules run in the establishment's zone, never in the device zone
/// (CLAUDE.md, section 6). The zone rules come from the `timezone` package and
/// are bundled with the app, so a change in Brazilian law needs a new build.
@immutable
final class EstablishmentTimeZone {
  const EstablishmentTimeZone._(this._location);

  /// São Paulo time, used by every launch city.
  static final EstablishmentTimeZone saoPaulo = EstablishmentTimeZone._(
    _lookUp('America/Sao_Paulo'),
  );

  /// Looks up an IANA zone by [name].
  static Result<EstablishmentTimeZone> parse(String name) {
    try {
      return Success(EstablishmentTimeZone._(_lookUp(name.trim())));
    } on tz.LocationNotFoundException {
      return const Failure(
        ValidationFailure(
          field: 'timeZone',
          reason: ValidationReason.unknownTimeZone,
        ),
      );
    }
  }

  static bool _loaded = false;

  static tz.Location _lookUp(String name) {
    if (!_loaded) {
      tz_data.initializeTimeZones();
      _loaded = true;
    }
    return tz.getLocation(name);
  }

  final tz.Location _location;

  /// The IANA name, such as `America/Sao_Paulo`.
  String get name => _location.name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EstablishmentTimeZone && other.name == name;

  @override
  int get hashCode => name.hashCode;

  @override
  String toString() => name;
}

/// An instant together with the establishment zone it is read in.
///
/// The instant is what the database stores (`timestamptz`); the zone gives the
/// wall-clock fields shown to the person and used by agenda rules.
///
/// When a wall time does not exist because the clock moves forward, it is
/// moved forward by the size of the jump (02:30 becomes 03:30). When a wall
/// time happens twice because the clock moves back, the first one is used.
@immutable
final class ZonedDateTime implements Comparable<ZonedDateTime> {
  /// Reads [instant] in [zone]. A local `DateTime` is converted to UTC first.
  ZonedDateTime.fromUtc(DateTime instant, this.zone)
    : _value = tz.TZDateTime.from(instant.toUtc(), zone._location);

  /// The wall time [year]-[month]-[day] [hour]:[minute] in [zone].
  ///
  /// Out-of-range values roll over, as in [DateTime]: day 32 of January is
  /// February 1.
  ZonedDateTime.local(
    this.zone,
    int year,
    int month,
    int day, [
    int hour = 0,
    int minute = 0,
  ]) : _value = tz.TZDateTime(zone._location, year, month, day, hour, minute);

  final tz.TZDateTime _value;

  /// The zone the instant is read in.
  final EstablishmentTimeZone zone;

  /// The instant, in UTC.
  DateTime get utc => _value.toUtc();

  /// The year in [zone].
  int get year => _value.year;

  /// The month in [zone], from 1 to 12.
  int get month => _value.month;

  /// The day of the month in [zone].
  int get day => _value.day;

  /// The hour in [zone], from 0 to 23.
  int get hour => _value.hour;

  /// The minute in [zone].
  int get minute => _value.minute;

  /// The day of the week in [zone], from [DateTime.monday] to
  /// [DateTime.sunday].
  int get weekday => _value.weekday;

  /// The difference between the wall time in [zone] and UTC.
  Duration get offset => _value.timeZoneOffset;

  /// The instant [duration] later, read in the same zone.
  ZonedDateTime add(Duration duration) =>
      ZonedDateTime.fromUtc(utc.add(duration), zone);

  /// The same wall time [days] later in the calendar, which is not always 24
  /// hours later when the zone changes its offset.
  ZonedDateTime plusDays(int days) =>
      ZonedDateTime.local(zone, year, month, day + days, hour, minute);

  /// The first instant of this day in [zone]: usually 00:00, or the first
  /// valid time when the clock jumps at midnight.
  ZonedDateTime startOfDay() => ZonedDateTime.local(zone, year, month, day);

  /// Whether this instant is before [other].
  bool isBefore(ZonedDateTime other) => utc.isBefore(other.utc);

  /// Whether this instant is after [other].
  bool isAfter(ZonedDateTime other) => utc.isAfter(other.utc);

  @override
  int compareTo(ZonedDateTime other) => utc.compareTo(other.utc);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ZonedDateTime && other.utc == utc && other.zone == zone;

  @override
  int get hashCode => Object.hash(utc, zone);

  /// ISO 8601 with the offset and the zone: `2026-11-16T09:00:00-03:00`
  /// followed by `[America/Sao_Paulo]`.
  @override
  String toString() {
    String two(int value) => value.toString().padLeft(2, '0');
    final sign = offset.isNegative ? '-' : '+';
    final offsetMinutes = offset.inMinutes.abs();
    return '${_value.year.toString().padLeft(4, '0')}-${two(month)}-'
        '${two(day)}T${two(hour)}:${two(minute)}:${two(_value.second)}'
        '$sign${two(offsetMinutes ~/ 60)}:${two(offsetMinutes % 60)}'
        '[${zone.name}]';
  }
}
