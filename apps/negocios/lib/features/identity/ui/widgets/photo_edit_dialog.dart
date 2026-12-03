import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/catalog_image.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/photo_upload_sheet.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What she decided on a photo already published.
sealed class PhotoEditResult {
  const PhotoEditResult();
}

/// "Salvar" with these fields.
final class PhotoEditSave extends PhotoEditResult {
  const PhotoEditSave(this.details);

  final PhotoDetails details;
}

/// "Apagar foto".
final class PhotoEditDelete extends PhotoEditResult {
  const PhotoEditDelete();
}

/// The fields of a photo published: the description and, in the
/// portfolio, the title, the label and the service; "Apagar foto" (not for
/// one the Horélia took down, which shows why). Null when she closes.
Future<PhotoEditResult?> showPhotoEdit(
  BuildContext context, {
  required CatalogPhoto photo,
  required bool portfolio,
  required bool canEdit,
  List<PhotoServiceOption> services = const [],
}) {
  final colors = HoreliaColors.of(context);
  return showDialog<PhotoEditResult>(
    context: context,
    barrierColor: colors.scrim,
    builder: (_) => Dialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: photoSheetMaxWidth),
        child: PhotoEditForm(
          photo: photo,
          portfolio: portfolio,
          canEdit: canEdit,
          services: services,
        ),
      ),
    ),
  );
}

class PhotoEditForm extends StatefulWidget {
  const PhotoEditForm({
    required this.photo,
    required this.portfolio,
    required this.canEdit,
    this.services = const [],
    super.key,
  });

  final CatalogPhoto photo;
  final bool portfolio;
  final bool canEdit;
  final List<PhotoServiceOption> services;

  @override
  State<PhotoEditForm> createState() => _PhotoEditFormState();
}

class _PhotoEditFormState extends State<PhotoEditForm> {
  late final _description = TextEditingController(
    text: widget.photo.description ?? '',
  );
  late final _title = TextEditingController(text: widget.photo.title ?? '');
  late final _tag = TextEditingController(text: widget.photo.tag ?? '');
  late String? _service = widget.photo.serviceId;

  @override
  void dispose() {
    _description.dispose();
    _title.dispose();
    _tag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final takenDown = widget.photo.takenDown;
    final editable = widget.canEdit;
    return Column(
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
                    widget.portfolio
                        ? l10n.photoNewPortfolio
                        : l10n.photoEditTitle,
                    style: HoreliaTextStyles.titleSm.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
              HIconButton(
                icon: HoreliaIcons.close,
                label: l10n.photoClose,
                onPressed: () => Navigator.of(context).pop(),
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
              children: [
                Semantics(
                  image: true,
                  label: widget.photo.description ?? l10n.photosNoDescription,
                  child: ExcludeSemantics(
                    child: CatalogImage(
                      photo: widget.photo,
                      height: 160,
                      radius: HoreliaRadii.cardRadius,
                    ),
                  ),
                ),
                if (takenDown != null)
                  HAlert(
                    tone: HAlertTone.error,
                    icon: HoreliaIcons.noAccess,
                    message: l10n.photoTakenDown(takenDown.reason),
                    closing: l10n.photosTakenDownClient,
                  ),
                if (widget.portfolio) ...[
                  HTextField(
                    label: l10n.photoTitle,
                    controller: _title,
                    enabled: editable,
                  ),
                  PhotoServicePicker(
                    services: widget.services,
                    value: _service,
                    enabled: editable,
                    onChanged: (id) => setState(() => _service = id),
                  ),
                  HTextField(
                    label: l10n.photoTag,
                    controller: _tag,
                    enabled: editable,
                  ),
                ],
                HTextField(
                  label: l10n.photoDescription,
                  helperText: l10n.photoDescriptionHint,
                  controller: _description,
                  enabled: editable,
                ),
              ],
            ),
          ),
        ),
        if (editable)
          Padding(
            padding: EdgeInsets.fromLTRB(
              HoreliaSpacing.s20,
              HoreliaSpacing.s8,
              HoreliaSpacing.s20,
              HoreliaSpacing.bottomAction(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: HoreliaSpacing.s8,
              children: [
                HButton.primary(
                  label: l10n.photoSave,
                  expand: true,
                  onPressed: () => Navigator.of(context).pop(
                    PhotoEditSave(
                      PhotoDetails(
                        description: _description.text,
                        title: _title.text,
                        tag: _tag.text,
                        serviceId: _service,
                        authorized: true,
                      ),
                    ),
                  ),
                ),
                if (takenDown == null)
                  HButton.text(
                    label: l10n.photosDelete,
                    leadingIcon: HoreliaIcons.delete,
                    danger: true,
                    onPressed: () =>
                        Navigator.of(context).pop(const PhotoEditDelete()),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
