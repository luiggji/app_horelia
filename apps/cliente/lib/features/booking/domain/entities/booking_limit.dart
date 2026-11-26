/// How many future appointments a place accepts from one client, as the
/// agenda said it when it refused a booking (`booking_limit_reached`, spec
/// 005). It rides as the cause of that `ConflictFailure`, so the review can
/// say the number.
final class BookingLimit {
  const BookingLimit(this.count);

  /// The limit of the place.
  final int count;

  @override
  String toString() => 'BookingLimit($count)';
}
