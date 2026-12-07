import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/push/domain/entities/push_message.dart';

part 'push_tap.freezed.dart';

/// A tap on a notification of Horélia, with the app closed, in the
/// background or open (FR-025).
@freezed
abstract class PushTap with _$PushTap {
  const factory PushTap({
    required PushKind kind,
    required String notificationId,

    /// Whether the notification is of the account signed in now. One of
    /// another account opens Início and shows nothing of it (FR-026).
    required bool forThisAccount,
    String? appointmentId,

    /// The request of a salon to join her history (spec 008).
    String? mergeRequestId,
  }) = PushTapData;
}
