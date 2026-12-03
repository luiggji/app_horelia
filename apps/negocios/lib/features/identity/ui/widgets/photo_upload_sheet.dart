import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/ui/identity_texts.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photo_upload_view_model.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Widest the sheet of a photo grows on a wide screen.
const double photoSheetMaxWidth = 460;

/// A service the portfolio can point at.
typedef PhotoServiceOption = ({String id, String name});

/// Opens the sheet of a new photo (NGW-15 "Enviar", NGW-14 logo and cover):
/// a dialog on a wide screen, a sheet on a phone. True when it was
/// published.
Future<bool> showPhotoUpload(
  BuildContext context, {
  required String establishmentId,
  required PhotoTarget target,
  required String title,
  PhotoLimits limits = const PhotoLimits(),
  List<PhotoServiceOption> services = const [],
  String? staffName,
}) async {
  final viewModel = getIt<PhotoUploadViewModel>(
    param1: (establishmentId: establishmentId, target: target),
  );
  final colors = HoreliaColors.of(context);
  Widget sheet(BuildContext sheetContext) => BlocProvider.value(
    value: viewModel,
    child: PhotoUploadSheet(
      title: title,
      limits: limits,
      services: services,
      staffName: staffName,
      portfolio: target.kind == PhotoKind.portfolio,
      onClose: (sent) => Navigator.of(sheetContext).pop(sent),
    ),
  );
  final bool? sent;
  if (HAgendaScale.isWide(context)) {
    sent = await showDialog<bool>(
      context: context,
      barrierColor: colors.scrim,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardLgRadius,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: photoSheetMaxWidth),
          child: sheet(dialogContext),
        ),
      ),
    );
  } else {
    sent = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      isDismissible: false,
      useSafeArea: true,
      backgroundColor: colors.surface,
      barrierColor: colors.scrim,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(HoreliaRadii.sheet),
        ),
      ),
      builder: sheet,
    );
  }
  await viewModel.close();
  return sent ?? false;
}

/// The content of the sheet of a new photo: the file and its preview, the
/// description for the screen reader, in the portfolio the title, the
/// label and the service, and the declaration without which "Publicar
/// foto" waits (FR-038).
class PhotoUploadSheet extends StatefulWidget {
  const PhotoUploadSheet({
    required this.title,
    required this.onClose,
    this.limits = const PhotoLimits(),
    this.services = const [],
    this.staffName,
    this.portfolio = false,
    super.key,
  });

  final String title;
  final PhotoLimits limits;
  final List<PhotoServiceOption> services;
  final String? staffName;
  final bool portfolio;
  final ValueChanged<bool> onClose;

  @override
  State<PhotoUploadSheet> createState() => _PhotoUploadSheetState();
}

class _PhotoUploadSheetState extends State<PhotoUploadSheet> {
  final _description = TextEditingController();
  final _title = TextEditingController();
  final _tag = TextEditingController();

  @override
  void dispose() {
    _description.dispose();
    _title.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<PhotoUploadViewModel, PhotoUploadState>(
    listenWhen: (_, current) => current is PhotoUploadSent,
    listener: (_, _) => widget.onClose(true),
    builder: (context, state) {
      final l10n = AppLocalizations.of(context);
      final colors = HoreliaColors.of(context);
      final viewModel = context.read<PhotoUploadViewModel>();
      final busy = viewModel.busy;
      final (photo, details, failure) = switch (state) {
        PhotoUploadReady(:final photo, :final details, :final failure) => (
          photo,
          details,
          failure,
        ),
        PhotoUploadSending(:final photo, :final details) => (
          photo,
          details,
          null,
        ),
        PhotoUploadChoosing(:final failure) => (null, null, failure),
        _ => (null, null, null),
      };
      final editable = state is PhotoUploadReady;
      final content = <Widget>[
        if (state is PhotoUploadPreparing)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s24),
            child: Center(
              child: HBrandLoader(
                size: HBrandLoader.small,
                semanticLabel: l10n.photoPreparing,
              ),
            ),
          )
        else if (photo == null) ...[
          Text(
            l10n.photoChooseHint,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          HButton.outline(
            label: l10n.photoChoose,
            leadingIcon: HoreliaIcons.add,
            expand: true,
            onPressed: () => unawaited(viewModel.choose()),
          ),
        ] else ...[
          Semantics(
            image: true,
            label: l10n.photoPreviewSemantic,
            child: ExcludeSemantics(
              child: ClipRRect(
                borderRadius: HoreliaRadii.cardRadius,
                child: AspectRatio(
                  aspectRatio: photo.width / photo.height,
                  child: Image.memory(
                    photo.small,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        ColoredBox(color: colors.babyPink),
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.photoFileInfo(
                    photo.name,
                    fileSizeText(photo.sourceBytes),
                  ),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              HButton.text(
                label: l10n.photoChangeFile,
                onPressed: editable
                    ? () => unawaited(viewModel.choose())
                    : null,
              ),
            ],
          ),
          if (widget.portfolio) ...[
            HTextField(
              label: l10n.photoTitle,
              controller: _title,
              enabled: editable,
              onChanged: viewModel.setTitle,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s6,
              children: [
                PhotoServicePicker(
                  services: widget.services,
                  value: details?.serviceId,
                  enabled: editable,
                  onChanged: viewModel.setService,
                ),
                if (widget.staffName case final name?)
                  Text(
                    l10n.photoServiceHint(name),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
            HTextField(
              label: l10n.photoTag,
              controller: _tag,
              enabled: editable,
              onChanged: viewModel.setTag,
            ),
          ],
          HTextField(
            label: l10n.photoDescription,
            helperText: l10n.photoDescriptionHint,
            controller: _description,
            enabled: editable,
            onChanged: viewModel.setDescription,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: HoreliaSpacing.s12,
            children: [
              HCheckbox(
                value: details?.authorized ?? false,
                semanticLabel: l10n.photoAuthorization,
                onChanged: editable
                    ? (value) => viewModel.setAuthorized(authorized: value)
                    : null,
              ),
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.photoAuthorization,
                        style: HoreliaTextStyles.label.copyWith(
                          color: colors.ink,
                        ),
                      ),
                      Text(
                        l10n.photoAuthorizationHint,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
        if (failure != null)
          HAlert(
            tone: HAlertTone.error,
            lead: photo == null ? null : l10n.photoFailedLead,
            message: l10n.photoRefusalLine(failure, widget.limits),
            closing: photo == null ? null : l10n.photoFailedMessage,
            announce: true,
          ),
      ];
      final authorized = details?.authorized ?? false;
      final footer = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          if (photo != null && !authorized)
            Text(
              l10n.photoAuthorizationNeeded,
              textAlign: TextAlign.center,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          HButton.primary(
            label: state is PhotoUploadSending
                ? l10n.photoSending
                : failure != null && photo != null
                ? l10n.photoRetry
                : l10n.photoPublish,
            loading: state is PhotoUploadSending,
            expand: true,
            onPressed: editable && authorized
                ? () => unawaited(viewModel.publish())
                : null,
          ),
        ],
      );
      return PopScope(
        canPop: !busy,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HoreliaSpacing.s20,
                HoreliaSpacing.s16,
                HoreliaSpacing.s8,
                HoreliaSpacing.s8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        widget.title,
                        style: HoreliaTextStyles.titleSm.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  HIconButton(
                    icon: HoreliaIcons.close,
                    label: l10n.photoClose,
                    onPressed: busy ? null : () => widget.onClose(false),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.line),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(HoreliaSpacing.s20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: HoreliaSpacing.s16,
                  children: content,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                HoreliaSpacing.s20,
                HoreliaSpacing.s8,
                HoreliaSpacing.s20,
                HoreliaSpacing.bottomAction(context),
              ),
              child: footer,
            ),
          ],
        ),
      );
    },
  );
}

/// The service of a photo of the portfolio: only those she does.
class PhotoServicePicker extends StatelessWidget {
  const PhotoServicePicker({
    required this.services,
    required this.value,
    required this.enabled,
    required this.onChanged,
    super.key,
  });

  final List<PhotoServiceOption> services;
  final String? value;
  final bool enabled;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    String? name;
    for (final service in services) {
      if (service.id == value) name = service.name;
    }
    final shown = name ?? l10n.photoServiceNone;
    final active = enabled && services.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: HoreliaSpacing.s6,
      children: [
        ExcludeSemantics(
          child: Text(
            l10n.photoService,
            style: HoreliaTextStyles.label.copyWith(color: colors.ink),
          ),
        ),
        Semantics(
          label: l10n.photoService,
          value: shown,
          button: true,
          enabled: active,
          excludeSemantics: true,
          child: PopupMenuButton<String>(
            enabled: active,
            tooltip: l10n.photoService,
            color: colors.surface,
            position: PopupMenuPosition.under,
            onSelected: onChanged,
            itemBuilder: (_) => [
              for (final service in services)
                PopupMenuItem<String>(
                  value: service.id,
                  child: Text(
                    service.name,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                ),
            ],
            child: Container(
              constraints: const BoxConstraints(
                minHeight: HoreliaSizes.control,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s16,
              ),
              decoration: BoxDecoration(
                color: active ? colors.surface : colors.offWhite,
                borderRadius: HoreliaRadii.fieldRadius,
                border: Border.all(color: colors.taupe),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      shown,
                      style: HoreliaTextStyles.body.copyWith(
                        color: name == null ? colors.muted : colors.ink,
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
            ),
          ),
        ),
      ],
    );
  }
}
