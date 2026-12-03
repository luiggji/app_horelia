import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/l10n/salon_refusals.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/ui/identity_texts.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_view_model.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/catalog_image.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/identity_preview.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/identity_tabs.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/photo_upload_sheet.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The colors offered to choose from (`V2-NGW-14-Identidade`); any other
/// goes by its code.
const List<String> identitySwatches = [
  '#5E7A64',
  '#8B5E83',
  '#A8566F',
  '#7A6A3A',
  '#3F6E80',
  '#9A5B3C',
  '#6D5BA5',
  '#4E4A4F',
];

/// Width of the preview beside the form.
const double identityPreviewWidth = 400;

/// NGW-14, the identity and the public profile (`V2-NGW-14-*`): logo and
/// cover (sent as photos, with the declaration), the color with its code
/// and the tone suggested when it gives no reading, the phrase with its
/// counter, the initials, the description, the Instagram, the comforts and
/// the payments, beside the preview of how the client sees it (DS-02).
class IdentityPage extends StatelessWidget {
  const IdentityPage({required this.establishmentId, super.key});

  final String establishmentId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<IdentityViewModel>(param1: establishmentId);
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _IdentityScreen(establishmentId: establishmentId),
  );
}

class _IdentityScreen extends StatelessWidget {
  const _IdentityScreen({required this.establishmentId});

  final String establishmentId;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<IdentityViewModel, IdentityState>(
        listenWhen: (_, current) => current is IdentityEditing && current.saved,
        listener: (context, _) => HToast.show(
          context,
          message: AppLocalizations.of(context).identitySavedToast,
        ),
        builder: (context, state) {
          final viewModel = context.read<IdentityViewModel>();
          final busy = state is IdentitySaving;
          return SalonShell(
            establishmentId: establishmentId,
            part: SalonPart.identity,
            canEdit: viewModel.form?.canEdit,
            locked: busy,
            child: UnsavedChangesGuard(
              dirty: viewModel.dirty || busy,
              child: switch (state) {
                IdentityLoading() => const IdentitySkeleton.identity(),
                IdentityFailure(:final failure) => IdentityFailureView(
                  failure: failure,
                  onRetry: () => unawaited(viewModel.retry()),
                ),
                IdentityEditing() || IdentitySaving() => _IdentityBody(
                  establishmentId: establishmentId,
                  form: viewModel.form!,
                  state: state,
                ),
              },
            ),
          );
        },
      );
}

/// Loading: blocks drawn in grey (DS-01).
class IdentitySkeleton extends StatelessWidget {
  const IdentitySkeleton({required this.label, super.key});

  const IdentitySkeleton.identity({super.key}) : label = null;

  /// What is loading, for the screen reader; null for the identity.
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label ?? AppLocalizations.of(context).identityLoading,
    child: const ExcludeSemantics(
      child: Padding(
        padding: EdgeInsets.all(HoreliaSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: HoreliaSpacing.s16,
          children: [
            HSkeleton(width: 220, height: 28),
            HSkeleton(height: 120),
            HSkeleton(width: 180),
            HSkeleton(height: 120),
          ],
        ),
      ),
    ),
  );
}

/// Could not open: not hers ("não encontrada" with a way out), offline or
/// an error, with "Tentar de novo". Never "não existe" for offline.
class IdentityFailureView extends StatelessWidget {
  const IdentityFailureView({
    required this.failure,
    required this.onRetry,
    this.offlineMessage,
    super.key,
  });

  final AppFailure failure;
  final VoidCallback onRetry;
  final String? offlineMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final notFound = failure is NotFoundFailure;
    final (icon, title, message) = switch (failure) {
      NotFoundFailure() => (
        HoreliaIcons.search,
        l10n.notFoundTitle,
        l10n.notFoundMessage,
      ),
      NetworkFailure() => (
        HoreliaIcons.offline,
        l10n.errorOfflineTitle,
        offlineMessage ?? l10n.errorOfflineMessage,
      ),
      _ => (
        HoreliaIcons.error,
        l10n.errorGenericTitle,
        l10n.errorGenericMessage,
      ),
    };
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: HStateView(
            icon: icon,
            title: title,
            message: message,
            actionLabel: notFound ? l10n.notFoundAction : l10n.previewRetry,
            onAction: notFound
                ? () => const EstablishmentsRoute(list: true).go(context)
                : onRetry,
          ),
        ),
      ),
    );
  }
}

class _IdentityBody extends StatefulWidget {
  const _IdentityBody({
    required this.establishmentId,
    required this.form,
    required this.state,
  });

  final String establishmentId;
  final IdentityForm form;
  final IdentityState state;

  @override
  State<_IdentityBody> createState() => _IdentityBodyState();
}

class _IdentityBodyState extends State<_IdentityBody> {
  late final TextEditingController _color = TextEditingController(
    text: widget.form.draft.accentColor ?? '',
  );
  late final TextEditingController _tagline = TextEditingController(
    text: widget.form.draft.tagline,
  );
  late final TextEditingController _initials = TextEditingController(
    text: widget.form.draft.initials,
  );
  late final TextEditingController _description = TextEditingController(
    text: widget.form.draft.description,
  );
  late final TextEditingController _instagram = TextEditingController(
    text: widget.form.draft.instagramHandle,
  );
  bool _colorFormat = true;

  IdentityViewModel get _viewModel => context.read<IdentityViewModel>();

  @override
  void didUpdateWidget(_IdentityBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    // "Descartar mudanças", a swatch and "Usar este tom" write back.
    final draft = widget.form.draft;
    void sync(TextEditingController controller, String value) {
      if (controller.text != value) controller.text = value;
    }

    if (draft.accentColor != null &&
        _color.text.toUpperCase() != draft.accentColor) {
      _color.text = draft.accentColor!;
      _colorFormat = true;
    }
    if (oldWidget.form.draft != draft && draft == widget.form.identity.saved) {
      sync(_tagline, draft.tagline);
      sync(_initials, draft.initials);
      sync(_description, draft.description);
      sync(_instagram, draft.instagramHandle);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _color,
      _tagline,
      _initials,
      _description,
      _instagram,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _colorTyped(String text) {
    final value = text.trim().toUpperCase();
    final hex = value.startsWith('#') ? value : '#$value';
    final valid = RegExp(r'^#[0-9A-F]{6}$').hasMatch(hex);
    setState(() => _colorFormat = valid || value.length < 7);
    if (valid) unawaited(_viewModel.chooseColor(hex));
  }

  Future<void> _sendBrand(PhotoKind kind) async {
    final l10n = AppLocalizations.of(context);
    final sent = await showPhotoUpload(
      context,
      establishmentId: widget.establishmentId,
      target: PhotoTarget(kind: kind),
      title: kind == PhotoKind.logo ? l10n.photoNewLogo : l10n.photoNewCover,
    );
    if (!mounted || !sent) return;
    HToast.show(context, message: l10n.photosPublishedToast);
    await _viewModel.photoSent();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final form = widget.form;
    final draft = form.draft;
    final identity = form.identity;
    final busy = widget.state is IdentitySaving;
    final editable = form.canEdit && !busy;
    final editing = widget.state is IdentityEditing
        ? widget.state as IdentityEditing
        : null;
    final errors = editing?.errors ?? const <IdentityField, String>{};
    final failure = editing?.failure;
    String? error(IdentityField field) {
      final code = errors[field];
      return code == null ? null : l10n.identityFieldLine(field, code);
    }

    String counter(String text, int max) =>
        l10n.identityCounter(text.trim().length, max);

    final accent = salonColor(draft.accentColor) ?? colors.plum;
    final brand = _Card(
      title: l10n.identityBrand,
      children: [
        _Pair(
          first: _BrandPhoto(
            label: l10n.identityLogo,
            image: HSalonLogo(
              initials: identity.shownInitials,
              accent: accent,
              image: logoImage(identity.logo),
              size: 64,
            ),
            semanticLabel: l10n.identityLogoSemantic,
            hint: identity.logo == null ? l10n.identityNoLogo : null,
            photo: identity.logo,
            action: identity.logo == null
                ? l10n.identitySendLogo
                : l10n.identityChangeLogo,
            onPressed: editable
                ? () => unawaited(_sendBrand(PhotoKind.logo))
                : null,
          ),
          second: _BrandPhoto(
            label: l10n.identityCover,
            image: CatalogImage(photo: identity.cover, width: 112, height: 64),
            semanticLabel: l10n.identityCoverSemantic,
            hint: identity.cover == null
                ? l10n.identityNoCover
                : l10n.identityCoverHint,
            photo: identity.cover,
            action: identity.cover == null
                ? l10n.identitySendCover
                : l10n.identityChangeCover,
            onPressed: editable
                ? () => unawaited(_sendBrand(PhotoKind.cover))
                : null,
          ),
        ),
        Text(
          l10n.identityColor,
          style: HoreliaTextStyles.label.copyWith(color: colors.ink),
        ),
        Wrap(
          spacing: HoreliaSpacing.s4,
          runSpacing: HoreliaSpacing.s4,
          children: [
            for (final hex in identitySwatches)
              _Swatch(
                hex: hex,
                selected: draft.accentColor == hex,
                onPressed: editable
                    ? () => unawaited(_viewModel.chooseColor(hex))
                    : null,
              ),
          ],
        ),
        HTextField(
          label: l10n.identityColorCode,
          controller: _color,
          enabled: editable,
          helperText: l10n.identityColorHint,
          errorText: !_colorFormat
              ? l10n.identityColorFormat
              : error(IdentityField.color),
          onChanged: _colorTyped,
        ),
        if (form.colorChecking)
          Text(
            l10n.identityColorChecking,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
        if (form.colorUnreadable && form.color?.suggested != null)
          _ColorSuggestionBox(
            chosen: form.color!.chosen,
            suggested: form.color!.suggested!,
            initials: identity.shownInitials,
            phrase: draft.tagline.trim().isEmpty
                ? identity.name
                : draft.tagline.trim(),
            enabled: editable,
          ),
        _Pair(
          first: HTextField(
            label: l10n.identityTagline,
            controller: _tagline,
            enabled: editable,
            helperText: counter(draft.tagline, IdentityLimits.tagline),
            errorText: error(IdentityField.tagline),
            textCapitalization: TextCapitalization.sentences,
            onChanged: _viewModel.setTagline,
          ),
          second: HTextField(
            label: l10n.identityInitials,
            controller: _initials,
            enabled: editable,
            helperText: counter(draft.initials, IdentityLimits.initials),
            errorText: error(IdentityField.initials),
            textCapitalization: TextCapitalization.characters,
            onChanged: _viewModel.setInitials,
          ),
          flexFirst: 3,
        ),
      ],
    );
    final profile = _Card(
      title: l10n.identityProfile,
      children: [
        HTextField(
          label: l10n.identityDescription,
          controller: _description,
          enabled: editable,
          maxLines: 4,
          helperText:
              '${l10n.identityDescriptionHint} '
              '${counter(draft.description, IdentityLimits.description)}',
          errorText: error(IdentityField.description),
          textCapitalization: TextCapitalization.sentences,
          onChanged: _viewModel.setDescription,
        ),
        HTextField(
          label: l10n.identityInstagram,
          controller: _instagram,
          enabled: editable,
          prefixText: '@',
          helperText: l10n.identityInstagramHint,
          errorText: error(IdentityField.instagram),
          onChanged: _viewModel.setInstagram,
        ),
        Text(
          l10n.identityAmenities,
          style: HoreliaTextStyles.label.copyWith(color: colors.ink),
        ),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            for (final amenity in Amenity.values)
              HChip(
                label: l10n.amenityLabel(amenity),
                selected: draft.amenities.contains(amenity),
                disabled: !editable,
                onPressed: () => _viewModel.toggleAmenity(amenity),
              ),
          ],
        ),
        Text(
          l10n.identityPayments,
          style: HoreliaTextStyles.label.copyWith(color: colors.ink),
        ),
        Wrap(
          spacing: HoreliaSpacing.s8,
          runSpacing: HoreliaSpacing.s8,
          children: [
            for (final method in PaymentMethod.values)
              HChip(
                label: l10n.paymentLabel(method),
                selected: draft.paymentMethods.contains(method),
                disabled: !editable,
                onPressed: () => _viewModel.togglePayment(method),
              ),
          ],
        ),
        Text(
          l10n.identityPaymentsHint,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
      ],
    );
    final preview = IdentityPreview(identity: identity, draft: draft);
    final padding = wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16;
    final content = SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        padding,
        HoreliaSpacing.s16,
        padding,
        HoreliaSpacing.s32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s16,
        children: [
          IdentityHeader(
            establishmentId: widget.establishmentId,
            photos: false,
            enabled: !busy && !form.dirty,
          ),
          if (!form.canEdit)
            Row(
              spacing: HoreliaSpacing.s8,
              children: [
                const ReadOnlyBadge(),
                Flexible(
                  child: Text(
                    l10n.identityReadOnlyHint,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          if (failure != null)
            HAlert(
              tone: HAlertTone.error,
              message: salonRefusalLine(l10n, failure),
              announce: true,
            ),
          if (wide && !HoreliaTextScale.isLarge(context))
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HoreliaSpacing.s16,
                    children: [brand, profile],
                  ),
                ),
                SizedBox(width: identityPreviewWidth, child: preview),
              ],
            )
          else ...[
            brand,
            profile,
            preview,
          ],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        if (form.canEdit) _IdentitySaveBar(dirty: form.dirty, busy: busy),
      ],
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => HCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: HoreliaTextStyles.titleSm.copyWith(
              color: HoreliaColors.of(context).plum,
            ),
          ),
        ),
        ...children,
      ],
    ),
  );
}

/// Two pieces side by side, one under the other when narrow.
class _Pair extends StatelessWidget {
  const _Pair({required this.first, required this.second, this.flexFirst = 1});

  final Widget first;
  final Widget second;
  final int flexFirst;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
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
          Expanded(flex: flexFirst, child: first),
          Expanded(child: second),
        ],
      );
    },
  );
}

/// The logo or the cover: the image, the button to send or change it, and
/// the reason when the Horélia took it down.
class _BrandPhoto extends StatelessWidget {
  const _BrandPhoto({
    required this.label,
    required this.image,
    required this.semanticLabel,
    required this.action,
    required this.onPressed,
    this.photo,
    this.hint,
  });

  final String label;
  final Widget image;
  final String semanticLabel;
  final String action;
  final VoidCallback? onPressed;
  final CatalogPhoto? photo;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final takenDown = photo?.takenDown;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s8,
      children: [
        Text(label, style: HoreliaTextStyles.label.copyWith(color: colors.ink)),
        Row(
          spacing: HoreliaSpacing.s12,
          children: [
            Semantics(
              image: true,
              label: photo?.description ?? semanticLabel,
              child: ExcludeSemantics(child: image),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (onPressed != null)
                    HButton.text(
                      label: action,
                      leadingIcon: HoreliaIcons.photo,
                      onPressed: onPressed,
                    ),
                  if (hint != null)
                    Text(
                      hint!,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (takenDown != null)
          HAlert(
            tone: HAlertTone.error,
            icon: HoreliaIcons.noAccess,
            message: l10n.photoTakenDown(takenDown.reason),
          ),
      ],
    );
  }
}

/// A color to choose, with its code for the screen reader.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.hex,
    required this.selected,
    required this.onPressed,
  });

  final String hex;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final color = salonColor(hex)!;
    return Semantics(
      label: AppLocalizations.of(context).identityColorSwatch(hex),
      button: true,
      selected: selected,
      enabled: onPressed != null,
      excludeSemantics: true,
      child: HPressable(
        onPressed: onPressed,
        builder: (context, states) => SizedBox.square(
          dimension: HoreliaSizes.touchTarget,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected || states.contains(WidgetState.focused)
                      ? colors.plum
                      : colors.surface,
                  width: 3,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Esta cor não dá leitura": the chosen and the suggested side by side,
/// each with its code written (FR-051), and "Usar #A8566F".
class _ColorSuggestionBox extends StatelessWidget {
  const _ColorSuggestionBox({
    required this.chosen,
    required this.suggested,
    required this.initials,
    required this.phrase,
    required this.enabled,
  });

  final String chosen;
  final String suggested;
  final String initials;
  final String phrase;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget sample(String hex, String tag, HTagTone tone) {
      final color = salonColor(hex)!;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s6,
        children: [
          Row(
            spacing: HoreliaSpacing.s8,
            children: [
              Text(
                hex,
                style: HoreliaTextStyles.label.copyWith(color: colors.ink),
              ),
              HTag(label: tag, tone: tone),
            ],
          ),
          HCard(
            child: Row(
              spacing: HoreliaSpacing.s8,
              children: [
                ExcludeSemantics(
                  child: HSalonLogo(initials: initials, accent: color),
                ),
                Expanded(
                  child: Text(
                    phrase,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: HoreliaTextStyles.titleSm.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s12,
      children: [
        HAlert(
          tone: HAlertTone.warning,
          message: l10n.identityColorSuggested(suggested),
          announce: true,
        ),
        _Pair(
          first: sample(chosen, l10n.identityColorNoReading, HTagTone.warning),
          second: sample(suggested, l10n.identityColorPasses, HTagTone.success),
        ),
        if (enabled)
          Align(
            alignment: Alignment.centerLeft,
            child: HButton.primary(
              label: l10n.identityColorUse(suggested),
              onPressed: () => unawaited(
                context.read<IdentityViewModel>().useSuggestedColor(),
              ),
            ),
          ),
      ],
    );
  }
}

class _IdentitySaveBar extends StatelessWidget {
  const _IdentitySaveBar({required this.dirty, required this.busy});

  final bool dirty;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<IdentityViewModel>();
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
                  Flexible(
                    child: Text(
                      l10n.identityUnsaved,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            if (dirty)
              HButton.text(
                label: l10n.identityDiscard,
                onPressed: busy ? null : viewModel.discard,
              ),
            HButton.primary(
              label: busy ? l10n.identitySaving : l10n.identitySave,
              loading: busy,
              onPressed: busy || !dirty
                  ? null
                  : () => unawaited(viewModel.save()),
            ),
          ],
        ),
      ),
    );
  }
}
