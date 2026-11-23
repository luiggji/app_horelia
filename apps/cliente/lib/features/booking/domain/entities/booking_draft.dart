import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_core/horelia_core.dart';

part 'booking_draft.freezed.dart';

/// One service of a booking in the making, as the client wants it, with who
/// does it.
@freezed
abstract class BookingLine with _$BookingLine {
  const factory BookingLine({
    required ServiceChoice choice,

    /// Who she chose; null for "sem preferência" (whoever is free first).
    Professional? professional,
  }) = _BookingLine;
}

/// A booking in the making (spec 002, data-model.md; CLI-30 to CLI-33): the
/// place, the services one after the other, and the time once she picks it.
@freezed
abstract class BookingDraft with _$BookingDraft {
  const factory BookingDraft({
    required Place place,

    /// The services, in the order they happen.
    required List<BookingLine> lines,

    /// When the first service starts, in the time zone of the place; null
    /// until she picks a time.
    ZonedDateTime? start,

    /// What she wants the place to know ("tenho alergia a acetona").
    String? note,
  }) = _BookingDraft;

  const BookingDraft._();

  /// The services as chosen.
  List<ServiceChoice> get choices => [for (final line in lines) line.choice];

  /// What she pays at the place.
  Money get total => choices.totalPrice;

  /// From the start of the first service to the end of the last.
  int get totalMinutes => choices.totalMinutes;

  /// When the last service ends; null until she picks a time.
  ZonedDateTime? get end => start?.add(Duration(minutes: totalMinutes));

  /// When each service starts, in order; empty until she picks a time.
  List<ZonedDateTime> get lineStarts {
    var cursor = start;
    if (cursor == null) return const [];
    final starts = <ZonedDateTime>[];
    for (final line in lines) {
      starts.add(cursor!);
      cursor = cursor.add(Duration(minutes: line.choice.durationMinutes));
    }
    return starts;
  }

  /// The place confirms this booking by hand instead of at once.
  bool get requiresApproval =>
      lines.any((line) => line.choice.service.requiresApproval);
}
