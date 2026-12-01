import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';

part 'agenda_state.freezed.dart';

/// What the agenda shows: the day (or the first day of the week), day or
/// week, and the professional chosen (null: all of them).
@freezed
abstract class AgendaQuery with _$AgendaQuery {
  const factory AgendaQuery({
    required SalonDate date,
    @Default(AgendaView.day) AgendaView view,
    String? staffMemberId,
  }) = _AgendaQuery;

  const AgendaQuery._();

  /// The first day asked for: the day, or the Sunday of its week.
  SalonDate get from => view == AgendaView.day ? date : date.startOfWeek;
}

/// NGW-03 (`contracts/app.md`, "Estados").
@freezed
sealed class AgendaState with _$AgendaState {
  const factory AgendaState.initial() = AgendaInitial;

  /// The skeleton of DS-01.
  const factory AgendaState.loading(AgendaQuery query) = AgendaLoading;

  /// Nothing booked or blocked in the period ("Nenhum horário neste dia").
  const factory AgendaState.empty({
    required AgendaQuery query,
    required SalonAgenda agenda,
    required DateTime now,
    DateTime? offlineSince,
  }) = AgendaEmpty;

  /// The agenda. [offlineSince] is the time of the last data while the
  /// connection is gone: the agenda stays and the actions are off (FR-031
  /// to FR-033).
  const factory AgendaState.success({
    required AgendaQuery query,
    required SalonAgenda agenda,
    required DateTime now,
    DateTime? offlineSince,
  }) = AgendaSuccess;

  /// She has no access to this salon anymore. [lostWhileOpen]: the access
  /// went while the agenda was on screen (a refresh was refused), so the
  /// screen leaves for the salon picker (T136, finding 4).
  const factory AgendaState.noPermission({@Default(false) bool lostWhileOpen}) =
      AgendaNoPermission;

  /// A salon she has no link to.
  const factory AgendaState.notFound() = AgendaNotFound;

  /// Opening failed: no connection, or anything else.
  const factory AgendaState.failure({
    required AgendaQuery query,
    required AppFailure failure,
  }) = AgendaFailure;
}
