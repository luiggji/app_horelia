import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/save_client_note.dart';

part 'client_note_view_model.freezed.dart';

/// The note of the salon about the client (NGW-25-Observacao).
@freezed
abstract class ClientNoteState with _$ClientNoteState {
  const factory ClientNoteState({
    /// The version on the server the screen read; null without a note.
    ClientNote? read,
    @Default('') String text,
    @Default(false) bool saving,

    /// Just saved ("Observação salva").
    @Default(false) bool saved,
    AppFailure? failure,

    /// Someone saved another version while she wrote: shown beside her
    /// text, with "Salvar o meu" and "Ficar com o dela".
    ClientNote? changed,
  }) = _ClientNoteState;

  const ClientNoteState._();

  /// The text differs from the version read.
  bool get dirty => text.trim() != (read?.body ?? '');

  bool get tooLong => text.trim().length > ClientNote.maxLength;

  bool get canSave => dirty && !tooLong && !saving;
}

/// The note (FR-017): 500 letters, empty erases, saved only over the
/// version read; when someone changed it meanwhile her text stays and the
/// other version comes beside it (R14). While it saves, the field waits
/// (rule 13); a failure keeps the text.
class ClientNoteViewModel extends Cubit<ClientNoteState> {
  ClientNoteViewModel(
    this._save, {
    required this.clientId,
    required this._analytics,
    ClientNote? initial,
  }) : super(ClientNoteState(read: initial, text: initial?.body ?? ''));

  final SaveClientNote _save;
  final Analytics _analytics;
  final String clientId;

  /// The record was read again: a newer note is taken when she has no text
  /// of her own.
  void reset(ClientNote? note) {
    if (state.saving || state.dirty) return;
    emit(ClientNoteState(read: note, text: note?.body ?? ''));
  }

  void edit(String text) {
    if (state.saving) return;
    emit(state.copyWith(text: text, saved: false, failure: null));
  }

  /// "Desfazer": back to the version read.
  void undo() {
    if (state.saving) return;
    emit(
      state.copyWith(
        text: state.read?.body ?? '',
        failure: null,
        changed: null,
      ),
    );
  }

  Future<void> save() => _send(over: state.read);

  /// "Salvar o meu": her text over the version she now saw.
  Future<void> keepMine() {
    final changed = state.changed;
    if (changed == null) return Future.value();
    return _send(over: changed);
  }

  /// "Ficar com o dela": the other version, nothing sent.
  void keepTheirs() {
    final changed = state.changed;
    if (changed == null || state.saving) return;
    emit(ClientNoteState(read: changed, text: changed.body));
  }

  Future<void> _send({required ClientNote? over}) async {
    if (state.saving || state.tooLong) return;
    emit(state.copyWith(saving: true, failure: null, saved: false));
    final result = await _save(
      clientId: clientId,
      body: state.text,
      read: over,
    );
    if (isClosed) return;
    switch (result) {
      case Success(value: NoteSaved(:final note)):
        unawaited(SalonBookingEvents.noteSaved(_analytics));
        emit(ClientNoteState(read: note, text: note?.body ?? '', saved: true));
      case Success(value: NoteChanged(:final current)):
        emit(state.copyWith(saving: false, changed: current));
      case Failure(:final failure):
        emit(state.copyWith(saving: false, failure: failure));
    }
  }
}
