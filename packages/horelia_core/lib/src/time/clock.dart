/// The source of the current time, always in UTC.
///
/// Agenda rules never read the device clock directly (CLAUDE.md, section 6):
/// they receive a [Clock], so tests can fix the time.
abstract interface class Clock {
  /// The current instant, in UTC.
  DateTime nowUtc();
}

/// The device clock, converted to UTC.
final class SystemClock implements Clock {
  /// Creates the system clock.
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// A clock that always returns the same instant. Meant for tests.
final class FixedClock implements Clock {
  /// Creates a clock stopped at [instant], converted to UTC.
  FixedClock(DateTime instant) : _instant = instant.toUtc();

  final DateTime _instant;

  @override
  DateTime nowUtc() => _instant;
}
