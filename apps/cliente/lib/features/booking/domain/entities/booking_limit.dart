/// How many future appointments (or waitlist days) a place accepts from
/// one client, as the agenda said it when it refused
/// (`booking_limit_reached`, `waitlist_limit_reached`, spec 005). It
/// rides as the cause of that `ConflictFailure`, so the screen can say the
/// number.
final class BookingLimit {
  const BookingLimit(this.count);

  /// The limit of the place.
  final int count;

  @override
  String toString() => 'BookingLimit($count)';
}
