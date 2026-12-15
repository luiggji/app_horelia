import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/observability/analytics.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';
import 'package:horelia_negocios/features/services/domain/repositories/salon_services_repository.dart';
import 'package:horelia_negocios/features/services/domain/use_cases/save_service_with_staff.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_state.dart';

/// NGW-08 (FR-010 to FR-015): creates or edits a service and who does it,
/// in one form. Changing the niche clears the kind and reads the kinds of
/// the new one (rule 14). Saving locks the form and a double tap saves
/// once; a refusal points at its field and keeps what she typed (rule 13).
/// Price or duration changed with appointments booked passes by the
/// preview first ([priceChange], FR-012). There is no price nor duration
/// per professional (FR-011).
class ServiceFormViewModel extends Cubit<ServiceFormState> {
  ServiceFormViewModel(
    this._repository,
    this._save, {
    required this.establishmentId,
    this.serviceId,
    this._analytics = const DisabledAnalytics(),
  }) : super(const ServiceFormState.loading());

  final SalonServicesRepository _repository;
  final Analytics _analytics;
  final SaveServiceWithStaff _save;
  final String establishmentId;

  /// Null for a new service.
  final String? serviceId;

  ServiceForm? get form => switch (state) {
    ServiceFormEditing(:final form) || ServiceFormSaving(:final form) => form,
    _ => null,
  };

  /// Something is being sent: the form, leaving and the menu wait.
  bool get busy => state is ServiceFormSaving;

  /// She has changes not saved (the guard asks before leaving).
  bool get dirty => state is ServiceFormEditing && (form?.dirty ?? false);

  /// The change of price or duration to preview before saving, or null.
  ServiceUpdateChange? get priceChange {
    final current = form;
    if (current == null) return null;
    return _save.priceChange(current.saved, current.draft);
  }

  Future<void> open() async {
    emit(const ServiceFormState.loading());
    final id = serviceId;
    final (read, niches, team) = await (
      id == null
          ? _repository.load(establishmentId)
          : _repository.loadService(establishmentId, id),
      _repository.niches(),
      _repository.team(establishmentId),
    ).wait;
    if (isClosed) return;
    if (read case Failure(:final failure)) {
      emit(ServiceFormState.failure(failure));
      return;
    }
    final services = read.valueOrNull!;
    if (id == null && !services.canEdit) {
      emit(const ServiceFormState.notAllowed());
      return;
    }
    final saved = id == null ? null : services.byId(id);
    final draft = saved == null ? const ServiceDraft() : ServiceDraft.of(saved);
    final types = saved == null
        ? const <ServiceType>[]
        : (await _repository.serviceTypes(saved.nicheId)).valueOrNull ??
              const <ServiceType>[];
    if (isClosed) return;
    emit(
      ServiceFormState.editing(
        ServiceForm(
          services: services,
          draft: draft,
          initial: draft,
          saved: saved,
          niches: niches.valueOrNull ?? const [],
          types: types,
          team: [
            for (final staff in team.valueOrNull ?? const <ServiceStaff>[])
              if (staff.active || draft.staffIds.contains(staff.id)) staff,
          ],
        ),
      ),
    );
  }

  Future<void> retry() => open();

  /// Applies [change] to what she typed, clearing the errors of [fields].
  void _edit(
    ServiceDraft Function(ServiceDraft draft) change, {
    Set<ServiceField> fields = const {},
  }) {
    final current = state;
    if (current is! ServiceFormEditing || !current.form.canEdit) return;
    emit(
      current.copyWith(
        form: current.form.copyWith(draft: change(current.form.draft)),
        errors: {
          for (final MapEntry(:key, :value) in current.errors.entries)
            if (!fields.contains(key)) key: value,
        },
      ),
    );
  }

  /// A new niche: the kind chosen before does not belong to it, so it is
  /// cleared and the kinds of [nicheId] are read (rule 14).
  Future<void> setNiche(String nicheId) async {
    final current = state;
    if (current is! ServiceFormEditing || !current.form.canEdit) return;
    if (current.form.draft.nicheId == nicheId) return;
    emit(
      current.copyWith(
        form: current.form.copyWith(
          draft: current.form.draft.copyWith(
            nicheId: nicheId,
            serviceTypeId: null,
          ),
          types: const [],
          typesLoading: true,
        ),
        errors: {
          for (final MapEntry(:key, :value) in current.errors.entries)
            if (key != ServiceField.niche && key != ServiceField.type)
              key: value,
        },
      ),
    );
    final types = await _repository.serviceTypes(nicheId);
    if (isClosed) return;
    final now = state;
    // Another niche was chosen meanwhile: its own answer counts.
    if (now is! ServiceFormEditing || now.form.draft.nicheId != nicheId) {
      return;
    }
    emit(
      now.copyWith(
        form: now.form.copyWith(
          types: types.valueOrNull ?? const [],
          typesLoading: false,
        ),
        failure: types.failureOrNull,
      ),
    );
  }

  void setType(String typeId) => _edit(
    (d) => d.copyWith(serviceTypeId: typeId),
    fields: {ServiceField.type},
  );

  void setName(String value) =>
      _edit((d) => d.copyWith(name: value), fields: {ServiceField.name});

  void setPriceMode(PriceMode mode) => _edit(
    (d) => d.copyWith(
      priceMode: mode,
      price: mode == PriceMode.onEvaluation ? null : d.price,
    ),
    fields: {ServiceField.price},
  );

  void setPrice(Money? price) =>
      _edit((d) => d.copyWith(price: price), fields: {ServiceField.price});

  void setDuration(Duration? duration) => _edit(
    (d) => d.copyWith(duration: duration),
    fields: {ServiceField.duration},
  );

  void setOptionsTitle(String value) => _edit(
    (d) => d.copyWith(optionsTitle: value),
    fields: {ServiceField.optionsTitle},
  );

  void setDescription(String value) => _edit(
    (d) => d.copyWith(description: value),
    fields: {ServiceField.description},
  );

  void setPreparationNote(String value) => _edit(
    (d) => d.copyWith(preparationNote: value),
    fields: {ServiceField.preparationNote},
  );

  void setBuffer(Duration value) =>
      _edit((d) => d.copyWith(buffer: value), fields: {ServiceField.buffer});

  void setMaintenanceCycle(int? days) => _edit(
    (d) => d.copyWith(maintenanceCycleDays: days),
    fields: {ServiceField.maintenanceCycle},
  );

  void addVariant() => _edit(
    (d) => d.copyWith(
      variants: [
        ...d.variants,
        const ServiceItem(name: ''),
      ],
    ),
    fields: {ServiceField.variants},
  );

  void updateVariant(int index, ServiceItem item) => _edit(
    (d) => d.copyWith(variants: [...d.variants]..[index] = item),
    fields: {ServiceField.variants},
  );

  void removeVariant(int index) => _edit(
    (d) => d.copyWith(variants: [...d.variants]..removeAt(index)),
    fields: {ServiceField.variants},
  );

  void addAddon() => _edit(
    (d) => d.copyWith(
      addons: [
        ...d.addons,
        const ServiceItem(name: ''),
      ],
    ),
    fields: {ServiceField.addons},
  );

  void updateAddon(int index, ServiceItem item) => _edit(
    (d) => d.copyWith(addons: [...d.addons]..[index] = item),
    fields: {ServiceField.addons},
  );

  void removeAddon(int index) => _edit(
    (d) => d.copyWith(addons: [...d.addons]..removeAt(index)),
    fields: {ServiceField.addons},
  );

  void toggleStaff(String staffId) => _edit((d) {
    final ids = {...d.staffIds};
    if (!ids.remove(staffId)) ids.add(staffId);
    return d.copyWith(staffIds: ids);
  }, fields: {ServiceField.staff});

  /// Back to what is saved ("Descartar mudanças").
  void discard() {
    final current = state;
    if (current is! ServiceFormEditing) return;
    emit(
      ServiceFormState.editing(
        current.form.copyWith(draft: current.form.initial),
      ),
    );
  }

  /// The field [failure] points at, when any.
  static ServiceField? fieldOf(AppFailure failure) {
    if (failure is! ConflictFailure) return null;
    return switch (failure.code) {
      ConflictCodes.invalidServiceName ||
      ConflictCodes.serviceNameTaken => ServiceField.name,
      ConflictCodes.priceRequired ||
      ConflictCodes.priceNotAllowed ||
      ConflictCodes.invalidPrice => ServiceField.price,
      ConflictCodes.invalidDuration => ServiceField.duration,
      ConflictCodes.variantsTooFew ||
      ConflictCodes.variantsNotAllowed ||
      ConflictCodes.variantIncomplete ||
      ConflictCodes.tooManyItems => ServiceField.variants,
      ConflictCodes.addonsNotAllowed => ServiceField.addons,
      ConflictCodes.serviceTypeInactive => ServiceField.type,
      ConflictCodes.invalidBuffer => ServiceField.buffer,
      ConflictCodes.invalidMaintenanceCycle => ServiceField.maintenanceCycle,
      ConflictCodes.staffMemberInactive ||
      ConflictCodes.staffServiceMismatch => ServiceField.staff,
      ConflictCodes.textTooLong ||
      ConflictCodes.vetoedTerm => switch (failure.detail) {
        'name' => ServiceField.name,
        'description' => ServiceField.description,
        'preparation_note' => ServiceField.preparationNote,
        'options_title' => ServiceField.optionsTitle,
        'variants' => ServiceField.variants,
        'addons' => ServiceField.addons,
        _ => null,
      },
      _ => null,
    };
  }

  ServiceFormState _refused(ServiceForm form, AppFailure failure) {
    final field = fieldOf(failure);
    return ServiceFormState.editing(
      form,
      errors: {?field: (failure as ConflictFailure).code!},
      failure: field == null ? failure : null,
    );
  }

  /// Saves the service and who does it, once. The preview sheet calls it
  /// when [priceChange] is not null.
  Future<Result<void>> commit() async {
    final current = state;
    if (current is! ServiceFormEditing || !current.form.canEdit) {
      return const Failure(UnexpectedFailure());
    }
    final form = current.form;
    emit(ServiceFormState.saving(form));
    final result = await _save(establishmentId, form.draft, saved: form.saved);
    if (isClosed) return result;
    switch (result) {
      case Success(:final value) when value.staffFailure != null:
        // The service is saved; only "quem faz" failed. The form keeps its
        // id, so trying again updates it instead of creating another.
        emit(
          _refused(
            form.copyWith(draft: _withId(form.draft, value.id)),
            value.staffFailure!,
          ),
        );
        return Failure(value.staffFailure!);
      case Success(:final value):
        // Only whether it is new (ADR-0023): never the name or the price.
        unawaited(
          _analytics.track(
            'catalog_service_saved',
            properties: {'action': form.isNew ? 'created' : 'updated'},
          ),
        );
        emit(ServiceFormState.saved(serviceId: value.id, created: form.isNew));
        return const Success(null);
      case Failure(:final failure):
        emit(_refused(form, failure));
        return Failure(failure);
    }
  }

  static ServiceDraft _withId(ServiceDraft draft, String id) => ServiceDraft(
    id: id,
    nicheId: draft.nicheId,
    serviceTypeId: draft.serviceTypeId,
    name: draft.name,
    priceMode: draft.priceMode,
    price: draft.price,
    duration: draft.duration,
    optionsTitle: draft.optionsTitle,
    variants: draft.variants,
    addons: draft.addons,
    description: draft.description,
    preparationNote: draft.preparationNote,
    buffer: draft.buffer,
    maintenanceCycleDays: draft.maintenanceCycleDays,
    staffIds: draft.staffIds,
  );

  Future<Result<void>> _status(
    Future<Result<void>> Function(String id) act, {
    ServiceStatus? after,
  }) async {
    final current = state;
    final saved = form?.saved;
    if (current is! ServiceFormEditing || saved == null) {
      return const Failure(UnexpectedFailure());
    }
    emit(ServiceFormState.saving(current.form));
    final result = await act(saved.id);
    if (isClosed) return result;
    if (result.isSuccess) {
      unawaited(
        _analytics.track(
          'catalog_service_status_changed',
          properties: {'status': after?.name ?? 'deleted'},
        ),
      );
    }
    switch (result) {
      case Success() when after == null:
        emit(const ServiceFormState.deleted());
      case Success():
        final updated = SalonService(
          id: saved.id,
          name: saved.name,
          nicheId: saved.nicheId,
          serviceType: saved.serviceType,
          status: after!,
          takenDown: saved.takenDown,
          priceMode: saved.priceMode,
          price: saved.price,
          duration: saved.duration,
          hasPhoto: saved.hasPhoto,
          staff: saved.staff,
          warnings: saved.warnings,
          description: saved.description,
          preparationNote: saved.preparationNote,
          optionsTitle: saved.optionsTitle,
          buffer: saved.buffer,
          maintenanceCycleDays: saved.maintenanceCycleDays,
          variants: saved.variants,
          addons: saved.addons,
        );
        emit(ServiceFormState.editing(current.form.copyWith(saved: updated)));
      case Failure(:final failure):
        emit(current.copyWith(failure: failure));
    }
    return result;
  }

  /// Pauses the service: the commit of the preview sheet.
  Future<Result<void>> pause() => _status(
    (id) => _repository.setStatus(id, ServiceStatus.paused),
    after: ServiceStatus.paused,
  );

  /// Puts it back; refused for one taken down by Horélia (FR-015).
  Future<Result<void>> reactivate() => _status(
    (id) => _repository.setStatus(id, ServiceStatus.active),
    after: ServiceStatus.active,
  );

  /// Deletes it, for good: the commit of the preview sheet.
  Future<Result<void>> delete() => _status(_repository.delete);
}
