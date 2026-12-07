import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_state.dart';
import 'package:horelia_negocios/features/services/ui/view_models/service_form_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of the column beside the form (photo, "Quem faz", status).
const double serviceFormSideWidth = 340;

/// Widest the form grows.
const double serviceFormMaxWidth = 1080;

/// Reads "80", "80,5", "1.234,56" or "R$ 80,00" as money; null for
/// anything else (the database then says the price is missing).
Money? parsePrice(String text) {
  final clean = text.replaceAll(r'R$', '').replaceAll(' ', '').trim();
  final match = RegExp(r'^(\d{1,3}(?:\.\d{3})*|\d+)(?:,(\d{1,2}))?$')
      .firstMatch(clean);
  if (match == null) return null;
  final reais = int.parse(match.group(1)!.replaceAll('.', ''));
  final cents = int.parse((match.group(2) ?? '0').padRight(2, '0'));
  return Money.fromCents(reais * 100 + cents);
}

/// "80,00", the price as it is typed.
String priceText(Money? price) =>
    price == null ? '' : price.format().replaceAll(r'R$', '').trim();

/// Minutes as typed, or null.
Duration? parseMinutes(String text) {
  final minutes = int.tryParse(text.trim());
  return minutes == null ? null : Duration(minutes: minutes);
}

/// NGW-08, a service (`V2-NGW-08-*`): everything spec 004 allows and "Quem
/// faz" in one form, inside the guard of unsaved changes; the price or
/// duration changed with appointments booked, pausing and deleting pass by
/// the sheet "O que muda" (NGW-16).
class ServiceFormPage extends StatelessWidget {
  const ServiceFormPage({
    required this.establishmentId,
    this.serviceId,
    super.key,
  });

  final String establishmentId;

  /// Null for a new service.
  final String? serviceId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<ServiceFormViewModel>(
        param1: (establishmentId: establishmentId, serviceId: serviceId),
      );
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _ServiceFormScreen(establishmentId: establishmentId),
  );
}

class _ServiceFormScreen extends StatefulWidget {
  const _ServiceFormScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<_ServiceFormScreen> {
  /// Grows when the fields must be filled again from the draft: on opening
  /// and on "Descartar mudanças".
  int _generation = 0;
  String? _savedName;

  ServiceFormViewModel get _viewModel => context.read<ServiceFormViewModel>();

  void _toList() =>
      ServicesRoute(establishmentId: widget.establishmentId).go(context);

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final form = _viewModel.form;
    if (form == null || _viewModel.busy) return;
    _savedName = form.draft.name.trim();
    final change = _viewModel.priceChange;
    if (change == null) {
      await _viewModel.commit();
      return;
    }
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: change,
      commit: _viewModel.commit,
      zone: form.services.zone,
      texts: ChangePreviewTexts(
        title: l10n.servicePriceSaveTitle,
        confirmLabel: l10n.servicePriceSaveConfirm,
        doneTitle: l10n.servicePriceSavedTitle,
        directMessage: l10n.servicePriceSavedToast,
      ),
    );
  }

  Future<void> _pause(ServiceForm form) async {
    final l10n = AppLocalizations.of(context);
    final saved = form.saved!;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: ServicePauseChange(saved.id),
      commit: _viewModel.pause,
      zone: form.services.zone,
      texts: ChangePreviewTexts(
        title: l10n.servicePauseTitle(saved.name),
        intro: l10n.servicePauseIntro,
        confirmLabel: l10n.servicePauseConfirm,
        doneTitle: l10n.servicePausedTitle(saved.name),
        directMessage: l10n.servicePausedToast(saved.name),
      ),
    );
  }

  Future<void> _delete(ServiceForm form) async {
    final l10n = AppLocalizations.of(context);
    final saved = form.saved!;
    _savedName = saved.name;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: ServiceDeleteChange(saved.id),
      commit: _viewModel.delete,
      zone: form.services.zone,
      texts: ChangePreviewTexts(
        title: l10n.serviceDeleteTitle(saved.name),
        intro: l10n.serviceDeleteIntro,
        confirmLabel: l10n.serviceDeleteConfirm,
        doneTitle: l10n.serviceDeletedTitle(saved.name),
        directMessage: l10n.serviceDeletedToast(saved.name),
        danger: true,
      ),
    );
  }

  Future<void> _reactivate(ServiceForm form) async {
    final l10n = AppLocalizations.of(context);
    final result = await _viewModel.reactivate();
    if (!mounted || result.isFailure) return;
    HToast.show(
      context,
      message: l10n.serviceReactivatedToast(form.saved!.name),
    );
  }

  void _listen(BuildContext context, ServiceFormState state) {
    final l10n = AppLocalizations.of(context);
    switch (state) {
      case ServiceFormNotAllowed():
        _toList();
        HToast.show(context, message: l10n.serviceOnlyOwner);
      case ServiceFormSaved(:final created):
        // After this frame: the guard of unsaved changes lets go first
        // (it still holds the "saving" of the frame before).
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _toList();
        });
        HToast.show(
          context,
          message: created
              ? l10n.serviceCreatedToast(_savedName ?? '')
              : l10n.serviceSavedToast,
        );
      case ServiceFormDeleted():
        _toList();
      case ServiceFormLoading() ||
          ServiceFormFailure() ||
          ServiceFormEditing() ||
          ServiceFormSaving():
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ServiceFormViewModel, ServiceFormState>(
        listener: _listen,
        listenWhen: (previous, current) =>
            current is ServiceFormNotAllowed ||
            current is ServiceFormSaved ||
            current is ServiceFormDeleted ||
            (previous is ServiceFormLoading && current is ServiceFormEditing),
        builder: (context, state) {
          final form = _viewModel.form;
          final busy = state is ServiceFormSaving;
          return SalonShell(
            establishmentId: widget.establishmentId,
            part: SalonPart.services,
            canEdit: form?.canEdit,
            locked: busy,
            child: UnsavedChangesGuard(
              dirty: _viewModel.dirty || busy,
              child: switch (state) {
                ServiceFormLoading() ||
                ServiceFormNotAllowed() ||
                ServiceFormSaved() ||
                ServiceFormDeleted() => const _FormLoading(),
                ServiceFormFailure(:final failure) => _FormFailure(
                  failure: failure,
                  onBack: _toList,
                ),
                ServiceFormEditing() || ServiceFormSaving() => _FormBody(
                  key: ValueKey('form-$_generation'),
                  form: form!,
                  state: state,
                  busy: busy,
                  onBack: _toList,
                  onSave: () => unawaited(_save()),
                  onDiscard: () {
                    _viewModel.discard();
                    setState(() => _generation++);
                  },
                  onPause: () => unawaited(_pause(form)),
                  onReactivate: () => unawaited(_reactivate(form)),
                  onDelete: () => unawaited(_delete(form)),
                  onPhoto: () => PhotosRoute(
                    establishmentId: widget.establishmentId,
                    kind: 'service',
                    service: form.saved!.id,
                  ).go(context),
                ),
              },
            ),
          );
        },
      );
}

class _FormLoading extends StatelessWidget {
  const _FormLoading();

  @override
  Widget build(BuildContext context) => Center(
    child: HBrandLoader(
      semanticLabel: AppLocalizations.of(context).serviceLoading,
    ),
  );
}

class _FormFailure extends StatelessWidget {
  const _FormFailure({required this.failure, required this.onBack});

  final AppFailure failure;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ServiceFormViewModel>();
    final (icon, title, message) = switch (failure) {
      NotFoundFailure() => (
        HoreliaIcons.search,
        l10n.serviceNotFoundTitle,
        l10n.serviceNotFoundMessage,
      ),
      NetworkFailure() => (
        HoreliaIcons.offline,
        l10n.errorOfflineTitle,
        l10n.errorOfflineMessage,
      ),
      _ => (
        HoreliaIcons.error,
        l10n.errorGenericTitle,
        l10n.errorGenericMessage,
      ),
    };
    final notFound = failure is NotFoundFailure;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: HStateView(
            icon: icon,
            title: title,
            message: message,
            actionLabel: notFound ? l10n.serviceBackToList : l10n.previewRetry,
            onAction: notFound ? onBack : () => unawaited(viewModel.retry()),
            secondaryLabel: notFound ? null : l10n.serviceBackToList,
            onSecondary: notFound ? null : onBack,
          ),
        ),
      ),
    );
  }
}

class _FormBody extends StatefulWidget {
  const _FormBody({
    required this.form,
    required this.state,
    required this.busy,
    required this.onBack,
    required this.onSave,
    required this.onDiscard,
    required this.onPause,
    required this.onReactivate,
    required this.onDelete,
    required this.onPhoto,
    super.key,
  });

  final ServiceForm form;
  final ServiceFormState state;
  final bool busy;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onDiscard;
  final VoidCallback onPause;
  final VoidCallback onReactivate;
  final VoidCallback onDelete;

  /// Opens the photo of the service in NGW-15.
  final VoidCallback onPhoto;

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _duration;
  late final TextEditingController _optionsTitle;
  late final TextEditingController _description;
  late final TextEditingController _preparation;
  late final TextEditingController _buffer;
  late final TextEditingController _cycle;
  final List<Key> _variantKeys = [];
  final List<Key> _addonKeys = [];
  int _next = 0;

  @override
  void initState() {
    super.initState();
    final draft = widget.form.draft;
    _name = TextEditingController(text: draft.name);
    _price = TextEditingController(text: priceText(draft.price));
    _duration = TextEditingController(
      text: draft.duration?.inMinutes.toString() ?? '',
    );
    _optionsTitle = TextEditingController(text: draft.optionsTitle);
    _description = TextEditingController(text: draft.description);
    _preparation = TextEditingController(text: draft.preparationNote);
    _buffer = TextEditingController(
      text: draft.buffer == Duration.zero ? '' : '${draft.buffer.inMinutes}',
    );
    _cycle = TextEditingController(
      text: draft.maintenanceCycleDays?.toString() ?? '',
    );
    for (var i = 0; i < draft.variants.length; i++) {
      _variantKeys.add(ValueKey('v${_next++}'));
    }
    for (var i = 0; i < draft.addons.length; i++) {
      _addonKeys.add(ValueKey('a${_next++}'));
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _price,
      _duration,
      _optionsTitle,
      _description,
      _preparation,
      _buffer,
      _cycle,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  ServiceFormViewModel get _viewModel => context.read<ServiceFormViewModel>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final form = widget.form;
    final draft = form.draft;
    final saved = form.saved;
    final editable = form.canEdit && !widget.busy;
    final editing = widget.state is ServiceFormEditing
        ? widget.state as ServiceFormEditing
        : null;
    final errors = editing?.errors ?? const <ServiceField, String>{};
    final failure = editing?.failure;
    String? error(ServiceField field) {
      final code = errors[field];
      return code == null
          ? null
          : salonRefusalLine(l10n, ConflictFailure(code: code));
    }

    final withOptions = draft.variants.isNotEmpty;
    final title = Wrap(
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Semantics(
          header: true,
          child: Text(
            saved?.name ?? l10n.serviceNewTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        if (saved != null &&
            saved.takenDown == null &&
            saved.status == ServiceStatus.active)
          HTag(label: l10n.serviceStatusActive, tone: HTagTone.success),
        if (saved != null &&
            saved.takenDown == null &&
            saved.status == ServiceStatus.paused)
          HTag(label: l10n.servicesPaused, tone: HTagTone.neutral),
        if (saved?.takenDown != null)
          HTag(
            label: l10n.servicesTakenDown,
            tone: HTagTone.warning,
            icon: HoreliaIcons.noAccess,
          ),
      ],
    );
    final main = [
      _Section(
        title: l10n.serviceSectionMain,
        children: [
          _Pair(
            first: _SelectField<String>(
              label: l10n.serviceNiche,
              value: draft.nicheId,
              items: {for (final niche in form.niches) niche.id: niche.name},
              enabled: editable,
              errorText: error(ServiceField.niche),
              onSelected: (id) => unawaited(_viewModel.setNiche(id)),
            ),
            second: _SelectField<String>(
              label: l10n.serviceType,
              value: draft.serviceTypeId,
              items: {for (final type in form.types) type.id: type.name},
              hint: draft.nicheId == null
                  ? l10n.serviceTypeChooseNiche
                  : form.typesLoading
                  ? l10n.serviceTypeLoading
                  : null,
              enabled: editable && !form.typesLoading && draft.nicheId != null,
              errorText: error(ServiceField.type),
              onSelected: _viewModel.setType,
            ),
          ),
          HTextField(
            label: l10n.serviceName,
            controller: _name,
            enabled: editable,
            errorText: error(ServiceField.name),
            textCapitalization: TextCapitalization.sentences,
            onChanged: _viewModel.setName,
          ),
        ],
      ),
      _Section(
        title: l10n.serviceSectionPrice,
        children: [
          Text(
            l10n.servicePriceMode,
            style: HoreliaTextStyles.label.copyWith(color: colors.ink),
          ),
          HSegmentedControl<PriceMode>(
            semanticLabel: l10n.servicePriceMode,
            value: draft.priceMode,
            expand: !wide,
            onChanged: editable ? _viewModel.setPriceMode : (_) {},
            segments: [
              HSegment(value: PriceMode.fixed, label: l10n.priceModeFixed),
              HSegment(value: PriceMode.from, label: l10n.priceModeFrom),
              HSegment(
                value: PriceMode.onEvaluation,
                label: l10n.priceModeOnEvaluation,
              ),
            ],
          ),
          if (!withOptions)
            _Pair(
              first: draft.priceMode == PriceMode.onEvaluation
                  ? null
                  : HTextField(
                      label: l10n.servicePrice,
                      controller: _price,
                      prefixText: r'R$ ',
                      enabled: editable,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      errorText: error(ServiceField.price),
                      onChanged: (text) =>
                          _viewModel.setPrice(parsePrice(text)),
                    ),
              second: HTextField(
                label: l10n.serviceDuration,
                labelSuffix: l10n.serviceMinutes,
                controller: _duration,
                enabled: editable,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                errorText: error(ServiceField.duration),
                onChanged: (text) => _viewModel.setDuration(parseMinutes(text)),
              ),
            )
          else
            Text(
              l10n.serviceWithOptionsNote,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          Text(
            l10n.serviceSamePriceNote,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
      ),
      _Section(
        title: l10n.serviceOptions,
        trailing: l10n.serviceOptional,
        subtitle: l10n.serviceOptionsHint,
        errorText: error(ServiceField.variants),
        children: [
          if (withOptions)
            HTextField(
              label: l10n.serviceOptionsTitle,
              controller: _optionsTitle,
              enabled: editable,
              errorText: error(ServiceField.optionsTitle),
              onChanged: _viewModel.setOptionsTitle,
            ),
          for (final (index, item) in draft.variants.indexed)
            _ItemRow(
              key: _variantKeys[index],
              item: item,
              nameLabel: l10n.serviceOptionName,
              enabled: editable,
              onChanged: (changed) => _viewModel.updateVariant(index, changed),
              onRemove: () {
                setState(() => _variantKeys.removeAt(index));
                _viewModel.removeVariant(index);
              },
            ),
          if (editable)
            Align(
              alignment: Alignment.centerLeft,
              child: HButton.text(
                label: l10n.serviceAddOption,
                leadingIcon: HoreliaIcons.add,
                onPressed: () {
                  setState(() => _variantKeys.add(ValueKey('v${_next++}')));
                  _viewModel.addVariant();
                },
              ),
            ),
        ],
      ),
      _Section(
        title: l10n.serviceAddons,
        trailing: l10n.serviceOptional,
        subtitle: l10n.serviceAddonsHint,
        errorText: error(ServiceField.addons),
        children: [
          for (final (index, item) in draft.addons.indexed)
            _ItemRow(
              key: _addonKeys[index],
              item: item,
              nameLabel: l10n.serviceAddonName,
              enabled: editable,
              onChanged: (changed) => _viewModel.updateAddon(index, changed),
              onRemove: () {
                setState(() => _addonKeys.removeAt(index));
                _viewModel.removeAddon(index);
              },
            ),
          if (editable)
            Align(
              alignment: Alignment.centerLeft,
              child: HButton.text(
                label: l10n.serviceAddAddon,
                leadingIcon: HoreliaIcons.add,
                onPressed: () {
                  setState(() => _addonKeys.add(ValueKey('a${_next++}')));
                  _viewModel.addAddon();
                },
              ),
            ),
        ],
      ),
      _Section(
        title: l10n.serviceSectionAbout,
        children: [
          HTextField(
            label: l10n.serviceDescription,
            controller: _description,
            enabled: editable,
            maxLines: 4,
            errorText: error(ServiceField.description),
            onChanged: _viewModel.setDescription,
          ),
          HTextField(
            label: l10n.servicePreparation,
            helperText: l10n.servicePreparationHint,
            controller: _preparation,
            enabled: editable,
            maxLines: 3,
            errorText: error(ServiceField.preparationNote),
            onChanged: _viewModel.setPreparationNote,
          ),
        ],
      ),
      _Section(
        title: l10n.serviceSectionCare,
        children: [
          _Pair(
            first: HTextField(
              label: l10n.serviceBuffer,
              labelSuffix: l10n.serviceMinutes,
              helperText: l10n.serviceBufferHint,
              controller: _buffer,
              enabled: editable,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              errorText: error(ServiceField.buffer),
              onChanged: (text) =>
                  _viewModel.setBuffer(parseMinutes(text) ?? Duration.zero),
            ),
            second: HTextField(
              label: l10n.serviceCycle,
              labelSuffix: l10n.serviceCycleDays,
              helperText: l10n.serviceCycleHint,
              controller: _cycle,
              enabled: editable,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              errorText: error(ServiceField.maintenanceCycle),
              onChanged: (text) =>
                  _viewModel.setMaintenanceCycle(int.tryParse(text.trim())),
            ),
          ),
        ],
      ),
    ];
    final side = [
      _Section(
        title: l10n.servicePhoto,
        children: [
          Text(
            l10n.servicePhotoNote,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        ],
      ),
      _Section(
        title: l10n.serviceStaff,
        subtitle: l10n.serviceStaffHint,
        errorText: error(ServiceField.staff),
        children: [
          if (form.team.isEmpty)
            Text(
              l10n.serviceStaffEmpty,
              style: HoreliaTextStyles.body.copyWith(color: colors.muted),
            ),
          for (final staff in form.team)
            _StaffRow(
              staff: staff,
              value: draft.staffIds.contains(staff.id),
              onChanged: editable
                  ? (_) => _viewModel.toggleStaff(staff.id)
                  : null,
            ),
        ],
      ),
      // The photo is chosen in NGW-15, with the declaration (FR-038).
      if (saved != null)
        _Section(
          title: l10n.servicePhotoSection,
          children: [
            Text(
              l10n.servicePhotoHint,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
            HButton.outline(
              label: l10n.servicePhotoOpen,
              leadingIcon: HoreliaIcons.image,
              expand: true,
              onPressed: widget.busy ? null : widget.onPhoto,
            ),
          ],
        ),
      if (saved != null && form.canEdit)
        _Section(
          title: l10n.serviceStatusSection,
          children: [
            if (saved.takenDown == null) ...[
              Text(
                saved.status == ServiceStatus.active
                    ? l10n.servicePauseHint
                    : l10n.servicePausedHint,
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              if (saved.status == ServiceStatus.active)
                HButton.outline(
                  label: l10n.servicePauseButton,
                  leadingIcon: HoreliaIcons.time,
                  expand: true,
                  onPressed: editable ? widget.onPause : null,
                )
              else
                HButton.outline(
                  label: l10n.serviceReactivateButton,
                  leadingIcon: HoreliaIcons.refresh,
                  expand: true,
                  onPressed: editable ? widget.onReactivate : null,
                ),
              Divider(height: HoreliaSpacing.s16, color: colors.line),
            ],
            Text(
              l10n.serviceDeleteHint,
              style: HoreliaTextStyles.body.copyWith(color: colors.ink),
            ),
            HButton.outline(
              label: l10n.serviceDeleteButton,
              leadingIcon: HoreliaIcons.delete,
              danger: true,
              expand: true,
              onPressed: editable ? widget.onDelete : null,
            ),
          ],
        ),
    ];
    final notices = [
      if (saved?.takenDown case final takenDown?)
        HAlert(
          tone: HAlertTone.error,
          icon: HoreliaIcons.noAccess,
          lead: l10n.servicesTakenDownLead,
          message: l10n.servicesTakenDownReason(takenDown.reason),
        ),
      if (!form.canEdit) HAlert(message: l10n.servicesReadOnlyHint),
      if (failure != null)
        HAlert(
          tone: HAlertTone.error,
          message: salonRefusalLine(l10n, failure),
          announce: true,
        ),
    ];
    final padding = wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16;
    // A form of known length: everything stays built, so the keyboard
    // walks every field and nothing typed is lost when it scrolls away.
    final content = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        padding,
        HoreliaSpacing.s16,
        padding,
        HoreliaSpacing.s32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Semantics(
              label: l10n.serviceBackSemantic,
              button: true,
              excludeSemantics: true,
              onTap: widget.busy ? null : widget.onBack,
              child: HButton.text(
                label: l10n.serviceBack,
                leadingIcon: HoreliaIcons.back,
                onPressed: widget.busy ? null : widget.onBack,
              ),
            ),
          ),
          title,
          const SizedBox(height: HoreliaSpacing.s16),
          for (final notice in notices) ...[
            notice,
            const SizedBox(height: HoreliaSpacing.s12),
          ],
          if (wide)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: serviceFormMaxWidth),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s24,
                children: [
                  Expanded(child: _Column(children: main)),
                  SizedBox(
                    width: serviceFormSideWidth,
                    child: _Column(children: side),
                  ),
                ],
              ),
            )
          else
            _Column(children: [...main, ...side]),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        if (form.canEdit)
          _SaveBar(
            dirty: form.dirty,
            busy: widget.busy,
            onSave: widget.onSave,
            onDiscard: widget.onDiscard,
          ),
      ],
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: HoreliaSpacing.s16,
    children: children,
  );
}

/// Two fields side by side, one under the other when narrow.
class _Pair extends StatelessWidget {
  const _Pair({required this.second, this.first});

  final Widget? first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final first = this.first;
      if (first == null) return second;
      if (constraints.maxWidth < 480 || HoreliaTextScale.isLarge(context)) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s16,
          children: [first, second],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s16,
        children: [
          Expanded(child: first),
          Expanded(child: second),
        ],
      );
    },
  );
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.children,
    this.subtitle,
    this.trailing,
    this.errorText,
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final String? errorText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: HoreliaTextStyles.titleSm.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          if (errorText != null)
            Text(
              errorText!,
              style: HoreliaTextStyles.caption.copyWith(color: colors.error),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// A field that opens a list to choose from.
class _SelectField<T> extends StatelessWidget {
  const _SelectField({
    required this.label,
    required this.value,
    required this.items,
    required this.enabled,
    required this.onSelected,
    this.hint,
    this.errorText,
  });

  final String label;
  final T? value;
  final Map<T, String> items;
  final bool enabled;
  final ValueChanged<T> onSelected;
  final String? hint;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final shown = items[value] ?? hint ?? l10n.serviceChoose;
    final active = enabled && items.isNotEmpty;
    final field = Container(
      constraints: const BoxConstraints(minHeight: HoreliaSizes.control),
      padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
      decoration: BoxDecoration(
        color: active ? colors.surface : colors.offWhite,
        borderRadius: HoreliaRadii.fieldRadius,
        border: Border.all(
          color: errorText != null ? colors.error : colors.taupe,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              shown,
              style: HoreliaTextStyles.body.copyWith(
                color: items[value] == null ? colors.muted : colors.ink,
              ),
            ),
          ),
          Icon(
            HoreliaIcons.expand,
            size: HoreliaSizes.iconSm,
            color: colors.plum,
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s6,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: HoreliaTextStyles.label.copyWith(color: colors.ink),
          ),
        ),
        Semantics(
          label: label,
          value: shown,
          button: true,
          enabled: active,
          excludeSemantics: true,
          child: PopupMenuButton<T>(
            enabled: active,
            tooltip: label,
            color: colors.surface,
            position: PopupMenuPosition.under,
            onSelected: onSelected,
            itemBuilder: (_) => [
              for (final MapEntry(:key, value: text) in items.entries)
                PopupMenuItem<T>(
                  value: key,
                  child: Text(
                    text,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                ),
            ],
            child: field,
          ),
        ),
        if (errorText != null)
          Text(
            errorText!,
            style: HoreliaTextStyles.caption.copyWith(color: colors.error),
          ),
      ],
    );
  }
}

/// An option or add-on: name, duration and price, with "Tirar".
class _ItemRow extends StatefulWidget {
  const _ItemRow({
    required this.item,
    required this.nameLabel,
    required this.enabled,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  final ServiceItem item;
  final String nameLabel;
  final bool enabled;
  final ValueChanged<ServiceItem> onChanged;
  final VoidCallback onRemove;

  @override
  State<_ItemRow> createState() => _ItemRowState();
}

class _ItemRowState extends State<_ItemRow> {
  late final TextEditingController _name = TextEditingController(
    text: widget.item.name,
  );
  late final TextEditingController _duration = TextEditingController(
    text: widget.item.duration?.inMinutes.toString() ?? '',
  );
  late final TextEditingController _price = TextEditingController(
    text: priceText(widget.item.price),
  );

  @override
  void dispose() {
    _name.dispose();
    _duration.dispose();
    _price.dispose();
    super.dispose();
  }

  ServiceItem _item() => ServiceItem(
    id: widget.item.id,
    name: _name.text,
    duration: parseMinutes(_duration.text),
    price: parsePrice(_price.text),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = widget.item.name.trim().isEmpty
        ? l10n.serviceItemUnnamed
        : widget.item.name;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s8,
      children: [
        Expanded(
          child: Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              SizedBox(
                width: 220,
                child: HTextField(
                  label: widget.nameLabel,
                  controller: _name,
                  enabled: widget.enabled,
                  onChanged: (_) => widget.onChanged(_item()),
                ),
              ),
              SizedBox(
                width: 120,
                child: HTextField(
                  label: l10n.serviceDuration,
                  labelSuffix: l10n.serviceMinutes,
                  controller: _duration,
                  enabled: widget.enabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => widget.onChanged(_item()),
                ),
              ),
              SizedBox(
                width: 140,
                child: HTextField(
                  label: l10n.servicePrice,
                  prefixText: r'R$ ',
                  controller: _price,
                  enabled: widget.enabled,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => widget.onChanged(_item()),
                ),
              ),
            ],
          ),
        ),
        if (widget.enabled)
          HIconButton(
            icon: HoreliaIcons.delete,
            label: l10n.serviceRemoveItem(name),
            onPressed: widget.onRemove,
          ),
      ],
    );
  }
}

class _StaffRow extends StatelessWidget {
  const _StaffRow({
    required this.staff,
    required this.value,
    required this.onChanged,
  });

  final ServiceStaff staff;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Row(
      spacing: HoreliaSpacing.s12,
      children: [
        HCheckbox(
          value: value,
          onChanged: onChanged,
          semanticLabel: staff.displayName,
        ),
        Expanded(
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  staff.displayName,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                if (staff.roleShort != null)
                  Text(
                    staff.roleShort!,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// "Mudanças não salvas", "Descartar mudanças" and "Salvar", fixed at the
/// bottom.
class _SaveBar extends StatelessWidget {
  const _SaveBar({
    required this.dirty,
    required this.busy,
    required this.onSave,
    required this.onDiscard,
  });

  final bool dirty;
  final bool busy;
  final VoidCallback onSave;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          HoreliaSpacing.s20,
          HoreliaSpacing.s12,
          HoreliaSpacing.s20,
          HoreliaSpacing.bottomAction(context),
        ),
        child: Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s8,
          children: [
            if (dirty)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: HoreliaSpacing.s6,
                children: [
                  Icon(
                    HoreliaIcons.edit,
                    size: HoreliaSizes.iconSm,
                    color: colors.muted,
                  ),
                  Text(
                    l10n.serviceUnsaved,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
            if (dirty)
              HButton.text(
                label: l10n.serviceDiscard,
                onPressed: busy ? null : onDiscard,
              ),
            HButton.primary(
              label: l10n.serviceSave,
              loading: busy,
              onPressed: busy || !dirty ? null : onSave,
            ),
          ],
        ),
      ),
    );
  }
}
