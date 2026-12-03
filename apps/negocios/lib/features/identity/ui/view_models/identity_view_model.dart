import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_state.dart';

/// NGW-14 (FR-035, FR-036): the color with its code and the tone the
/// database suggests when it gives no reading ("Usar este tom"), the phrase
/// with its counter, the initials, the description, the Instagram, the
/// comforts and the payments; the logo and the cover go as photos and read
/// the identity again. Saving locks and sends once; a refusal points at its
/// field and keeps what she typed.
class IdentityViewModel extends Cubit<IdentityState> {
  IdentityViewModel(
    this._repository,
    this._analytics, {
    required this.establishmentId,
  }) : super(const IdentityState.loading());

  final SalonIdentityRepository _repository;
  final Analytics _analytics;
  final String establishmentId;

  IdentityForm? get form => switch (state) {
    IdentityEditing(:final form) || IdentitySaving(:final form) => form,
    _ => null,
  };

  bool get busy => state is IdentitySaving;

  bool get dirty => form?.dirty ?? false;

  Future<void> open() async {
    emit(const IdentityState.loading());
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => IdentityState.editing(IdentityForm.of(value)),
      Failure(:final failure) => IdentityState.failure(failure),
    });
  }

  Future<void> retry() => open();

  /// A logo or a cover was sent: the identity is read again, keeping what
  /// she typed and did not save yet.
  Future<void> photoSent() async {
    final current = state;
    if (current is! IdentityEditing) return;
    final result = await _repository.load(establishmentId);
    if (isClosed) return;
    final now = state;
    if (now is! IdentityEditing) return;
    switch (result) {
      case Success(:final value):
        emit(
          now.copyWith(form: now.form.copyWith(identity: value), failure: null),
        );
      case Failure(:final failure):
        emit(now.copyWith(failure: failure));
    }
  }

  void _edit(
    IdentityDraft Function(IdentityDraft draft) change, [
    IdentityField? field,
  ]) {
    final current = state;
    if (current is! IdentityEditing || !current.form.canEdit) return;
    emit(
      IdentityState.editing(
        current.form.copyWith(draft: change(current.form.draft)),
        errors: {...current.errors}..remove(field),
      ),
    );
  }

  /// A color chosen: the database says whether it gives reading.
  Future<void> chooseColor(String hex) async {
    final current = state;
    final color = hex.toUpperCase();
    if (current is! IdentityEditing || !current.form.canEdit) return;
    if (current.form.draft.accentColor == color) return;
    emit(
      IdentityState.editing(
        current.form.copyWith(
          draft: current.form.draft.copyWith(accentColor: color),
          color: null,
          colorChecking: true,
        ),
        errors: {...current.errors}..remove(IdentityField.color),
      ),
    );
    final result = await _repository.suggestColor(color);
    if (isClosed) return;
    final now = state;
    // Another color was chosen meanwhile: its own answer counts.
    if (now is! IdentityEditing || now.form.draft.accentColor != color) return;
    switch (result) {
      case Success(:final value):
        emit(
          now.copyWith(
            form: now.form.copyWith(color: value, colorChecking: false),
          ),
        );
      case Failure(:final failure):
        emit(
          now.copyWith(
            form: now.form.copyWith(colorChecking: false),
            errors: failure is ConflictFailure
                ? {...now.errors, IdentityField.color: failure.code ?? ''}
                : now.errors,
            failure: failure is ConflictFailure ? null : failure,
          ),
        );
    }
  }

  /// "Usar este tom": the darker tone the database suggested.
  Future<void> useSuggestedColor() async {
    final suggested = form?.color?.suggested;
    if (suggested == null) return;
    await chooseColor(suggested);
  }

  void setTagline(String value) =>
      _edit((d) => d.copyWith(tagline: value), IdentityField.tagline);

  void setInitials(String value) =>
      _edit((d) => d.copyWith(initials: value), IdentityField.initials);

  void setDescription(String value) =>
      _edit((d) => d.copyWith(description: value), IdentityField.description);

  void setInstagram(String value) =>
      _edit((d) => d.copyWith(instagramHandle: value), IdentityField.instagram);

  void toggleAmenity(Amenity amenity) => _edit((d) {
    final set = {...d.amenities};
    if (!set.remove(amenity)) set.add(amenity);
    return d.copyWith(amenities: set);
  });

  void togglePayment(PaymentMethod method) => _edit((d) {
    final set = {...d.paymentMethods};
    if (!set.remove(method)) set.add(method);
    return d.copyWith(paymentMethods: set);
  });

  /// "Descartar mudanças".
  void discard() {
    final current = state;
    if (current is! IdentityEditing) return;
    emit(IdentityState.editing(IdentityForm.of(current.form.identity)));
  }

  /// The field [failure] points at, when any.
  static IdentityField? fieldOf(AppFailure failure) {
    if (failure is! ConflictFailure) return null;
    return switch (failure.code) {
      PhotoCodes.invalidAccentColor => IdentityField.color,
      PhotoCodes.invalidTagline => IdentityField.tagline,
      PhotoCodes.invalidInitials => IdentityField.initials,
      PhotoCodes.invalidDescription => IdentityField.description,
      PhotoCodes.invalidInstagram => IdentityField.instagram,
      ConflictCodes.vetoedTerm ||
      ConflictCodes.textTooLong => switch (failure.detail) {
        'tagline' => IdentityField.tagline,
        'description' => IdentityField.description,
        _ => null,
      },
      _ => null,
    };
  }

  /// "Salvar": a field over its limit or a color without reading is told
  /// and nothing is sent; else it sends once.
  Future<void> save() async {
    final current = state;
    if (current is! IdentityEditing ||
        !current.form.canEdit ||
        !current.form.dirty) {
      return;
    }
    final form = current.form;
    final errors = {
      for (final field in form.draft.tooLong) field: ConflictCodes.textTooLong,
      if (form.colorUnreadable)
        IdentityField.color: PhotoCodes.invalidAccentColor,
    };
    if (errors.isNotEmpty) {
      emit(IdentityState.editing(form, errors: errors));
      return;
    }
    emit(IdentityState.saving(form));
    final result = await _repository.save(establishmentId, form.draft);
    if (isClosed) return;
    switch (result) {
      case Success():
        unawaited(_analytics.track('identity_saved'));
        emit(
          IdentityState.editing(
            IdentityForm(
              identity: form.identity.copyWith(saved: form.draft),
              draft: form.draft,
              color: form.color,
            ),
            saved: true,
          ),
        );
      case Failure(:final failure):
        final field = fieldOf(failure);
        emit(
          IdentityState.editing(
            form,
            errors: {
              if (field != null && failure is ConflictFailure)
                field: failure.code ?? '',
            },
            failure: field == null ? failure : null,
          ),
        );
    }
  }
}
