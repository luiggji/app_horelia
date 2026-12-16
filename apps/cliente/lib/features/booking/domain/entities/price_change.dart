import 'package:horelia_core/horelia_core.dart';

/// The total of now, as the agenda said it when it refused a booking whose
/// price changed after the review (`price_changed`, spec 009, US-097). It
/// rides as the cause of that `ConflictFailure`, so the review can say it.
final class PriceChange {
  const PriceChange(this.total);

  /// What the booking costs now.
  final Money total;

  @override
  String toString() => 'PriceChange(${total.cents})';
}
