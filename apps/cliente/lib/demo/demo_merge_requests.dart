import 'package:horelia_cliente/demo/demo_places.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';

/// The request of Studio Bela Flor to join the history it typed for the
/// demonstration client (spec 008, CLI-47): 6 visits and 1 appointment,
/// with a week to answer from the day the app opens. Never real data.
abstract final class DemoMergeRequests {
  /// The id of the request, the one of its notification.
  static const String belaFlorId = 'merge-request-bela-flor';

  /// The visits that happened at the Studio on that record.
  static const int completed = 6;

  /// The appointments still to come on that record.
  static const int upcoming = 1;

  /// The letters of the Studio, in its color: it has no logo here.
  static const String initials = 'BF';
  static const int accentColor = 0xFF5E7A64;

  /// Where the Studio is, as the request says it.
  static const String addressLine = 'Centro · Santo Antônio da Platina';

  /// The request seen from [nowUtc]: sent a little before, it ends in six
  /// days at 12:00 in the time zone of the Studio.
  static MergeRequest belaFlor(
    DateTime nowUtc, {
    MergeRequestStatus status = MergeRequestStatus.pending,
  }) {
    final today = ZonedDateTime.fromUtc(nowUtc, DemoPlaces.timeZone);
    const studio = DemoPlaces.studioBelaFlor;
    return MergeRequest(
      id: belaFlorId,
      status: status,
      establishmentId: studio.id,
      establishmentName: studio.name,
      initials: initials,
      accentColor: accentColor,
      addressLine: addressLine,
      completedCount: completed,
      upcomingCount: upcoming,
      expiresAt: ZonedDateTime.local(
        DemoPlaces.timeZone,
        today.year,
        today.month,
        today.day + 6,
        12,
      ),
    );
  }
}
