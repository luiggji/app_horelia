import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_state.dart';
import 'package:horelia_negocios/features/registration/ui/view_models/registration_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The IANA zones of Brazil the form offers.
const List<String> brazilZones = [
  'America/Sao_Paulo',
  'America/Manaus',
  'America/Cuiaba',
  'America/Rio_Branco',
  'America/Noronha',
];

/// The name of [zone] for her.
String zoneLabel(AppLocalizations l10n, String zone) => switch (zone) {
  'America/Manaus' => l10n.timezoneManaus,
  'America/Cuiaba' => l10n.timezoneCuiaba,
  'America/Rio_Branco' => l10n.timezoneRioBranco,
  'America/Noronha' => l10n.timezoneNoronha,
  _ => l10n.timezoneBrasilia,
};

/// The name of [kind] for her.
String kindLabel(AppLocalizations l10n, EstablishmentKind kind) =>
    switch (kind) {
      EstablishmentKind.salon => l10n.kindSalon,
      EstablishmentKind.studio => l10n.kindStudio,
      EstablishmentKind.clinic => l10n.kindClinic,
      EstablishmentKind.solo => l10n.kindSolo,
      EstablishmentKind.homeService => l10n.kindHomeService,
    };

/// The line of a refusal of the registration, beside its field.
String registrationRefusalLine(AppLocalizations l10n, AppFailure failure) =>
    switch (failure) {
      ConflictFailure(code: 'invalid_document') => l10n.refusalInvalidDocument,
      ConflictFailure(code: 'invalid_phone') => l10n.refusalInvalidPhone,
      ConflictFailure(code: 'invalid_email') => l10n.refusalInvalidEmail,
      ConflictFailure(code: 'invalid_address') => l10n.refusalInvalidAddress,
      ConflictFailure(code: 'invalid_timezone') => l10n.refusalInvalidTimezone,
      ConflictFailure(code: 'slug_invalid') => l10n.refusalSlugInvalid,
      ConflictFailure(code: 'slug_reserved') => l10n.refusalSlugReserved,
      ConflictFailure(code: 'slug_unavailable') => l10n.refusalSlugUnavailable,
      ConflictFailure(code: 'invalid_name' || 'invalid_display_name') =>
        l10n.refusalInvalidName,
      ConflictFailure(code: ConflictCodes.establishmentNotApproved) =>
        l10n.refusalNotApproved,
      NetworkFailure() => failureLine(l10n, failure),
      _ => l10n.registrationSaveFailed,
    };

/// NGW-34, the registration data of the salon (`/e/:id/registration`):
/// the owner edits, the management reads, the professional sees that it is
/// the owner's (FR-055, FR-056). With P1-A there is no map: Horélia
/// checks the point.
class RegistrationPage extends StatelessWidget {
  const RegistrationPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<RegistrationViewModel>(param1: establishmentId);
      unawaited(viewModel.load());
      return viewModel;
    },
    child: _Registration(establishmentId: establishmentId),
  );
}

class _Registration extends StatelessWidget {
  const _Registration({required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocConsumer<RegistrationViewModel, RegistrationState>(
      listenWhen: (previous, current) =>
          current is RegistrationReady &&
          current.saved &&
          (previous is! RegistrationReady || !previous.saved),
      listener: (context, state) {
        final ready = state as RegistrationReady;
        HToast.show(
          context,
          message: ready.registration.approved
              ? l10n.registrationSavedLive
              : l10n.registrationSaved,
        );
      },
      builder: (context, state) {
        final viewModel = context.read<RegistrationViewModel>();
        final ready = state is RegistrationReady ? state : null;
        return SalonShell(
          establishmentId: establishmentId,
          area: SalonArea.registration,
          canEdit: ready?.registration.canEdit,
          locked: ready != null && ready.action != RegistrationAction.none,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(HoreliaSpacing.s20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s16,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.registrationTitle,
                        style: HoreliaTextStyles.titleLg.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                    Text(
                      l10n.registrationIntro,
                      style: HoreliaTextStyles.body.copyWith(
                        color: colors.muted,
                      ),
                    ),
                    switch (state) {
                      RegistrationLoading() => Semantics(
                        label: l10n.loading,
                        liveRegion: true,
                        excludeSemantics: true,
                        child: const Column(
                          spacing: HoreliaSpacing.s12,
                          children: [
                            HSkeleton(
                              height: 240,
                              borderRadius: HoreliaRadii.cardRadius,
                            ),
                            HSkeleton(
                              height: 160,
                              borderRadius: HoreliaRadii.cardRadius,
                            ),
                          ],
                        ),
                      ),
                      RegistrationOwnerOnly() => HStateView(
                        icon: HoreliaIcons.locked,
                        title: l10n.registrationOwnerOnlyTitle,
                        message: l10n.registrationOwnerOnlyMessage,
                      ),
                      RegistrationFailure(:final failure) => HStateView(
                        icon: failureMessage(l10n, failure).icon,
                        title: failureMessage(l10n, failure).title,
                        message: failureMessage(l10n, failure).message,
                        actionLabel: l10n.bannerRetry,
                        onAction: () => unawaited(viewModel.load()),
                      ),
                      RegistrationReady(:final registration)
                          when !registration.canEdit =>
                        _ReadOnly(registration: registration),
                      RegistrationReady() => RegistrationForm(state: state),
                    },
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// What the management reads: name, address and WhatsApp (FR-056).
class _ReadOnly extends StatelessWidget {
  const _ReadOnly({required this.registration});

  final SalonRegistration registration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget line(String label, String? value) => Padding(
      padding: const EdgeInsets.only(bottom: HoreliaSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          Text(
            value ?? '',
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        HCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              line(l10n.registrationName, registration.name),
              line(l10n.registrationAddressTitle, registration.address.oneLine),
              line(l10n.registrationWhatsapp, registration.whatsapp),
            ],
          ),
        ),
        HAlert(
          icon: HoreliaIcons.locked,
          message:
              '${l10n.registrationReadOnly} ${l10n.registrationOwnerOnlyNote}',
        ),
      ],
    );
  }
}

/// The form of the owner. What she typed stays when the database refuses
/// it, with the reason beside the field; a new build gives it back
/// (FR-040, the guard of spec 009).
class RegistrationForm extends StatefulWidget {
  const RegistrationForm({required this.state, super.key});

  final RegistrationReady state;

  @override
  State<RegistrationForm> createState() => _RegistrationFormState();
}

class _RegistrationFormState extends State<RegistrationForm> {
  late final Map<String, TextEditingController> _fields;
  late EstablishmentKind _kind;
  late String _zone;
  Map<String, String> _initial = const {};

  static const List<String> _keys = [
    'name',
    'document',
    'whatsapp',
    'email',
    'slug',
    'postal',
    'street',
    'number',
    'complement',
    'district',
    'city',
    'state',
  ];

  @override
  void initState() {
    super.initState();
    final registration = widget.state.registration;
    final address = registration.address;
    final values = <String, String>{
      'name': registration.name,
      'document': registration.private?.document ?? '',
      'whatsapp': _localPhone(registration.whatsapp),
      'email': registration.private?.contactEmail ?? '',
      'slug': registration.slug ?? '',
      'postal': address.postalCode ?? '',
      'street': address.street ?? '',
      'number': address.number ?? '',
      'complement': address.complement ?? '',
      'district': address.district ?? '',
      'city': address.city ?? '',
      'state': address.state ?? '',
      'kind': (registration.kind ?? EstablishmentKind.salon).name,
      'zone': registration.timezone ?? brazilZones.first,
    };
    _initial = values;
    _fields = {
      for (final key in _keys) key: TextEditingController(text: values[key]),
    };
    _kind = registration.kind ?? EstablishmentKind.salon;
    _zone = brazilZones.contains(registration.timezone)
        ? registration.timezone!
        : brazilZones.first;
    for (final controller in _fields.values) {
      controller.addListener(_changed);
    }
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _localPhone(String? e164) {
    if (e164 == null) return '';
    final digits = e164.replaceAll(RegExp(r'\D'), '');
    return digits.startsWith('55') ? digits.substring(2) : digits;
  }

  Map<String, String> get _values => {
    for (final key in _keys) key: _fields[key]!.text,
    'kind': _kind.name,
    'zone': _zone,
  };

  bool get _dirty {
    final values = _values;
    return values.entries.any((entry) => _initial[entry.key] != entry.value);
  }

  void _restore(Map<String, String> fields) {
    for (final key in _keys) {
      final value = fields[key];
      if (value != null) _fields[key]!.text = value;
    }
    setState(() {
      _kind = EstablishmentKind.values.firstWhere(
        (kind) => kind.name == fields['kind'],
        orElse: () => _kind,
      );
      if (brazilZones.contains(fields['zone'])) _zone = fields['zone']!;
    });
  }

  RegistrationDraft get _draft => RegistrationDraft(
    name: _fields['name']!.text,
    kind: _kind,
    document: _fields['document']!.text,
    whatsapp: _fields['whatsapp']!.text,
    contactEmail: _fields['email']!.text,
    timezone: _zone,
    slug: _fields['slug']!.text,
    address: SalonAddress(
      postalCode: _fields['postal']!.text,
      street: _fields['street']!.text,
      number: _fields['number']!.text,
      complement: _fields['complement']!.text,
      district: _fields['district']!.text,
      city: _fields['city']!.text,
      state: _fields['state']!.text,
    ),
  );

  @override
  void didUpdateWidget(RegistrationForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Saved: what is on screen is the new start.
    if (widget.state.saved && !oldWidget.state.saved) _initial = _values;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final state = widget.state;
    final registration = state.registration;
    final viewModel = context.read<RegistrationViewModel>();
    final saving = state.action == RegistrationAction.saving;
    final busy = state.action != RegistrationAction.none;
    final refusal = state.refusal;
    String? errorOf(RegistrationField field) =>
        refusal != null && state.field == field
        ? registrationRefusalLine(l10n, refusal)
        : null;
    Widget field(
      String key,
      String label, {
      String? hint,
      String? error,
      TextInputType? keyboard,
      IconData? icon,
    }) => HTextField(
      label: label,
      controller: _fields[key],
      helperText: hint,
      errorText: error,
      keyboardType: keyboard,
      leadingIcon: icon,
      enabled: !busy,
    );
    return UnsavedChangesGuard(
      dirty: _dirty,
      draft: () => _values,
      onRestore: _restore,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s16,
        children: [
          HCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s16,
              children: [
                field(
                  'name',
                  l10n.registrationName,
                  error: errorOf(RegistrationField.name),
                ),
                _Select<EstablishmentKind>(
                  label: l10n.registrationKind,
                  value: _kind,
                  options: EstablishmentKind.values,
                  labelOf: (kind) => kindLabel(l10n, kind),
                  onChanged: busy
                      ? null
                      : (kind) => setState(() => _kind = kind),
                ),
                field(
                  'document',
                  l10n.registrationDocument,
                  hint: l10n.registrationDocumentHint,
                  error: errorOf(RegistrationField.document),
                ),
                field(
                  'whatsapp',
                  l10n.registrationWhatsapp,
                  keyboard: TextInputType.phone,
                  icon: HoreliaIcons.chat,
                  error: errorOf(RegistrationField.whatsapp),
                ),
                field(
                  'email',
                  l10n.registrationEmail,
                  hint: l10n.registrationEmailHint,
                  keyboard: TextInputType.emailAddress,
                  icon: HoreliaIcons.email,
                  error: errorOf(RegistrationField.contactEmail),
                ),
                _Select<String>(
                  label: l10n.registrationTimezone,
                  value: _zone,
                  options: brazilZones,
                  labelOf: (zone) => zoneLabel(l10n, zone),
                  onChanged: busy
                      ? null
                      : (zone) => setState(() => _zone = zone),
                  error: errorOf(RegistrationField.timezone),
                ),
              ],
            ),
          ),
          HCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s16,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    l10n.registrationAddressTitle,
                    style: HoreliaTextStyles.titleMd.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
                if (errorOf(RegistrationField.address) case final String line)
                  HAlert(tone: HAlertTone.error, message: line),
                field('street', l10n.registrationStreet),
                Row(
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Expanded(child: field('number', l10n.registrationNumber)),
                    Expanded(
                      flex: 2,
                      child: field('complement', l10n.registrationComplement),
                    ),
                  ],
                ),
                field('district', l10n.registrationDistrict),
                Row(
                  spacing: HoreliaSpacing.s12,
                  children: [
                    Expanded(
                      flex: 3,
                      child: field('city', l10n.registrationCity),
                    ),
                    Expanded(child: field('state', l10n.registrationState)),
                  ],
                ),
                field(
                  'postal',
                  l10n.registrationPostalCode,
                  keyboard: TextInputType.number,
                ),
                HAlert(
                  icon: HoreliaIcons.map,
                  message: registration.hasLocation
                      ? l10n.registrationPointDone
                      : l10n.registrationPointHorelia,
                ),
                if (_kind == EstablishmentKind.homeService)
                  HAlert(message: l10n.registrationHomeService),
                field(
                  'slug',
                  l10n.registrationSlug,
                  hint: l10n.registrationSlugHint,
                  error: errorOf(RegistrationField.slug),
                ),
              ],
            ),
          ),
          if (refusal != null && state.field == null)
            HAlert(
              tone: HAlertTone.error,
              message: registrationRefusalLine(l10n, refusal),
              announce: true,
            ),
          if (registration.approved)
            HCard(
              child: HSwitchRow(
                label: l10n.registrationListedLabel,
                value: registration.listed,
                onChanged: busy
                    ? null
                    : (listed) =>
                          unawaited(viewModel.setListed(listed: listed)),
              ),
            ),
          Text(
            l10n.registrationOwnerOnlyNote,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HButton.primary(
              label: saving ? l10n.registrationSaving : l10n.registrationSave,
              loading: saving,
              onPressed: busy ? null : () => unawaited(viewModel.save(_draft)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Select<T> extends StatelessWidget {
  const _Select({
    required this.label,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    this.error,
  });

  final String label;
  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T>? onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s4,
      children: [
        Text(label, style: HoreliaTextStyles.label.copyWith(color: colors.ink)),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          decoration: InputDecoration(errorText: error),
          items: [
            for (final option in options)
              DropdownMenuItem<T>(
                value: option,
                child: Text(
                  labelOf(option),
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (option) {
                  if (option != null) onChanged!(option);
                },
        ),
      ],
    );
  }
}
