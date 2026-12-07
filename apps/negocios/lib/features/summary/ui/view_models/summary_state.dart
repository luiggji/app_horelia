import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';

part 'summary_state.freezed.dart';

/// NGW-36, the summary of a month.
@freezed
sealed class SummaryState with _$SummaryState {
  /// Reading [month]; the month already on screen stays as it comes.
  const factory SummaryState.loading(SummaryMonth month, {SalonSummary? kept}) =
      SummaryLoading;

  const factory SummaryState.ready(SummaryMonth month, SalonSummary summary) =
      SummaryReady;

  /// The summary is the owner's (FR-035).
  const factory SummaryState.ownerOnly() = SummaryOwnerOnly;

  const factory SummaryState.failure(SummaryMonth month, AppFailure failure) =
      SummaryFailure;
}
