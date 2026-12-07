import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';

part 'fit_in_view_model.freezed.dart';

/// The field of the start of a fit-in (NGW-22, "Encaixe"): what she typed
/// and the hour it holds, never converted by the computer's zone.
@freezed
abstract class FitInFieldState with _$FitInFieldState {
  const factory FitInFieldState({
    @Default('') String text,
    FitInTime? time,

    /// Typed, but not an hour ("25:00", "8h").
    @Default(false) bool invalid,
  }) = _FitInFieldState;
}

/// Reads the start typed for a fit-in: `8:30`, `08:30` or `0830`. Whether
/// that hour exists that day (daylight saving), is in the past or is out of
/// the working hours is for the database to say (rule 17).
class FitInViewModel extends Cubit<FitInFieldState> {
  FitInViewModel({FitInTime? initial})
    : super(
        initial == null
            ? const FitInFieldState()
            : FitInFieldState(text: initial.label, time: initial),
      );

  static final RegExp _withColon = RegExp(r'^(\d{1,2}):(\d{2})$');
  static final RegExp _digits = RegExp(r'^(\d{1,2})(\d{2})$');

  /// The hour in [text], or null.
  static FitInTime? parse(String text) {
    final value = text.trim();
    final match = _withColon.firstMatch(value) ?? _digits.firstMatch(value);
    if (match == null) return null;
    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) return null;
    return FitInTime(hour, minute);
  }

  void edit(String text) {
    final time = parse(text);
    emit(
      FitInFieldState(
        text: text,
        time: time,
        invalid: text.trim().isNotEmpty && time == null,
      ),
    );
  }
}
