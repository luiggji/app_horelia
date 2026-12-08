import 'package:horelia_cliente/features/appointments/data/mappers/appointment_mapper.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/salon_merge/data/models/merge_request_dto.dart';
import 'package:horelia_cliente/features/salon_merge/domain/entities/merge_request.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Turns the answers and refusals of the merge functions into entities and
/// failures (spec 008, contracts/rpc-cliente.md, "Pedido de junção").
abstract final class MergeRequestMapper {
  /// The request, with its dates in the time zone of the salon. [mediaUrl]
  /// turns the path of the logo in the bucket of the catalog into its
  /// address. Without the initials, the color or the street in the answer,
  /// the initials come from the name, the ring takes the color of the app
  /// ([AppointmentMapper.defaultAccent]) and the line says the district and
  /// the city.
  static MergeRequest toRequest(
    MergeRequestDto dto, {
    required String Function(String path) mediaUrl,
  }) {
    final zone = AppointmentMapper.timeZone(dto.timezone);
    final logo = dto.logoPath;
    final answeredAt = dto.answeredAt;
    return MergeRequest(
      id: dto.id,
      status: status(dto.state),
      establishmentId: dto.establishmentId,
      establishmentName: dto.establishmentName,
      initials: _initials(dto),
      accentColor: AppointmentMapper.accent(dto.accentColor),
      completedCount: dto.completedCount < 0 ? 0 : dto.completedCount,
      upcomingCount: dto.upcomingCount < 0 ? 0 : dto.upcomingCount,
      expiresAt: ZonedDateTime.fromUtc(dto.expiresAt, zone),
      logoRef: logo == null ? null : mediaUrl(logo),
      addressLine:
          _street(dto.addressLine) ?? addressLine(dto.district, dto.city),
      answeredAt: answeredAt == null
          ? null
          : ZonedDateTime.fromUtc(answeredAt, zone),
    );
  }

  static String _initials(MergeRequestDto dto) {
    final given = dto.initials?.trim() ?? '';
    return given.isEmpty ? initialsOf(dto.establishmentName) : given;
  }

  static String? _street(String? line) {
    final value = line?.trim() ?? '';
    return value.isEmpty ? null : value;
  }

  /// "Centro · Santo Antônio da Platina", leaving out what is blank; null
  /// when both are.
  static String? addressLine(String? district, String? city) {
    final parts = [
      for (final part in [district, city])
        if (part != null && part.trim().isNotEmpty) part.trim(),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// What the database answered to her choice.
  static MergeAnswer toAnswer(MergeAnswerDto dto) => MergeAnswer(
    status: status(dto.state),
    movedAppointments: dto.movedAppointments < 0 ? 0 : dto.movedAppointments,
  );

  /// A state of the request (`state` in the answer). One the app does not
  /// know breaks the contract.
  static MergeRequestStatus status(String value) => switch (value) {
    'pending' => MergeRequestStatus.pending,
    'expired' => MergeRequestStatus.expired,
    'accepted' => MergeRequestStatus.accepted,
    'declined' => MergeRequestStatus.declined,
    'cancelled' => MergeRequestStatus.cancelled,
    _ => throw FormatException('unknown merge request state $value'),
  };

  /// [failure] as the screen reads it: the refusal `merge_request_answered`
  /// carries the state another phone gave it ([AnsweredMergeRequest]); a
  /// detail it cannot read leaves the failure as it is.
  static AppFailure failure(AppFailure failure) => switch (failure) {
    ConflictFailure(
      code: ConflictCodes.mergeRequestAnswered,
      :final cause,
      :final stackTrace,
    ) =>
      switch (_answeredStatus(cause)) {
        final status? => ConflictFailure(
          code: ConflictCodes.mergeRequestAnswered,
          cause: AnsweredMergeRequest(status),
          stackTrace: stackTrace,
        ),
        null => failure,
      },
    _ => failure,
  };

  static MergeRequestStatus? _answeredStatus(Object? cause) {
    if (cause is! PostgrestException) return null;
    final detail = cause.details?.toString().trim() ?? '';
    try {
      return status(detail);
    } on FormatException {
      return null;
    }
  }
}
