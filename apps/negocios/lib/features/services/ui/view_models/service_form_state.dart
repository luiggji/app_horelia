import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/domain/entities/service_draft.dart';

part 'service_form_state.freezed.dart';

/// The fields of NGW-08 a refusal can point at.
enum ServiceField {
  niche,
  type,
  name,
  price,
  duration,
  variants,
  addons,
  description,
  preparationNote,
  optionsTitle,
  buffer,
  maintenanceCycle,
  staff,
}

/// What the form holds: the salon's services, the service as saved (null
/// when new), what she typed and the lists to choose from.
@freezed
abstract class ServiceForm with _$ServiceForm {
  const factory ServiceForm({
    required SalonServices services,
    required ServiceDraft draft,
    required ServiceDraft initial,
    SalonService? saved,
    @Default([]) List<Niche> niches,
    @Default([]) List<ServiceType> types,
    @Default(false) bool typesLoading,
    @Default([]) List<ServiceStaff> team,
  }) = _ServiceForm;

  const ServiceForm._();

  /// She changed something not saved yet.
  bool get dirty => draft != initial;

  bool get canEdit => services.canEdit;

  bool get isNew => saved == null && draft.id == null;
}

/// NGW-08, a service (new or saved).
@freezed
sealed class ServiceFormState with _$ServiceFormState {
  const factory ServiceFormState.loading() = ServiceFormLoading;

  /// Could not open: offline, an error, or a service deleted or of another
  /// salon (`NotFoundFailure`).
  const factory ServiceFormState.failure(AppFailure failure) =
      ServiceFormFailure;

  /// A new service without `can_edit`: back to the list with "Só a dona
  /// muda os serviços".
  const factory ServiceFormState.notAllowed() = ServiceFormNotAllowed;

  /// Editing. [errors]: the fields a refusal points at; [failure]: the
  /// refusal or failure of the last action, with everything typed kept
  /// (rule 13).
  const factory ServiceFormState.editing(
    ServiceForm form, {
    @Default({}) Map<ServiceField, String> errors,
    AppFailure? failure,
  }) = ServiceFormEditing;

  /// Saving or changing the status: the form is locked (rule 13).
  const factory ServiceFormState.saving(ServiceForm form) = ServiceFormSaving;

  /// Saved; [created] for a new one.
  const factory ServiceFormState.saved({
    required String serviceId,
    required bool created,
  }) = ServiceFormSaved;

  /// Deleted: back to the list.
  const factory ServiceFormState.deleted() = ServiceFormDeleted;
}
