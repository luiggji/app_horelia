import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/niche.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';

part 'home_feed.freezed.dart';

/// Something the client had before and can book again in one tap (CLI-10,
/// "Agendar de novo").
@freezed
abstract class RebookSuggestion with _$RebookSuggestion {
  const factory RebookSuggestion({
    required String serviceName,
    required String placeName,
    required String placeSlug,

    /// Where the photo of the service is: an asset path or a URL.
    required String imageRef,
  }) = _RebookSuggestion;
}

/// A reminder that a service is due again, written by the back end from the
/// maintenance cycle of the service ("Seus cílios estão no 18º dia").
@freezed
abstract class CareReminder with _$CareReminder {
  const factory CareReminder({
    required String title,
    required String message,
    required String placeSlug,
  }) = _CareReminder;
}

/// Everything Início shows (CLI-10 with an account, CLI-11 for a guest).
@freezed
abstract class HomeFeed with _$HomeFeed {
  const factory HomeFeed({
    required List<Niche> niches,
    required List<PlaceSummary> nearby,

    /// The client's first name; null for a guest.
    String? firstName,

    /// Where her photo is; null for a guest or without a photo.
    String? avatarRef,
    @Default(0) int unreadNotifications,
    AppointmentSummary? nextAppointment,
    @Default(<RebookSuggestion>[]) List<RebookSuggestion> bookAgain,
    CareReminder? reminder,
  }) = _HomeFeed;

  const HomeFeed._();

  /// Using the app without an account.
  bool get isGuest => firstName == null;
}
