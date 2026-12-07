import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/features/identity/domain/entities/catalog_photo.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_slots.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/ui/identity_texts.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/photos_view_model.dart';
import 'package:horelia_negocios/features/identity/ui/views/identity_page.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/catalog_image.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/identity_tabs.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/photo_edit_dialog.dart';
import 'package:horelia_negocios/features/identity/ui/widgets/photo_upload_sheet.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of a photo in the grid.
const double photoTileWidth = 220;

/// Height of a photo in the grid.
const double photoTileHeight = 150;

/// NGW-15, the photos (`V2-NGW-15-*`): the gallery (up to 12), the photo of
/// each service and the photo and portfolio of each professional (up to
/// 30), each with its description for the screen reader; moved by "Mover"
/// in its menu; taken down by the Horélia, marked with the reason (the
/// client does not see it). Every new photo passes by the sheet with the
/// declaration (FR-038).
///
/// The screens of services (NGW-08) and of the team (NGW-10) reach it by
/// [PhotosRoute]: `?kind=portfolio&staff=<id>` opens the portfolio of a
/// professional, `?kind=service&service=<id>` the photos of the services;
/// without `kind` it opens on the gallery.
class PhotosPage extends StatelessWidget {
  const PhotosPage({
    required this.establishmentId,
    this.section = PhotoSection.gallery,
    this.staffMemberId,
    this.serviceId,
    super.key,
  });

  final String establishmentId;
  final PhotoSection section;
  final String? staffMemberId;
  final String? serviceId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<PhotosViewModel>(
        param1: (
          establishmentId: establishmentId,
          section: section,
          staffMemberId: staffMemberId,
          serviceId: serviceId,
        ),
      );
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _PhotosScreen(establishmentId: establishmentId),
  );
}

class _PhotosScreen extends StatelessWidget {
  const _PhotosScreen({required this.establishmentId});

  final String establishmentId;

  void _listen(BuildContext context, PhotosState state) {
    final l10n = AppLocalizations.of(context);
    if (state case PhotosSuccess(:final notice?)) {
      HToast.show(
        context,
        message: switch (notice) {
          PhotosNotice.published => l10n.photosPublishedToast,
          PhotosNotice.saved => l10n.photosSavedToast,
          PhotosNotice.deleted => l10n.photosDeletedToast,
          PhotosNotice.moved => l10n.photosMovedToast,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<PhotosViewModel, PhotosState>(
        listenWhen: (previous, current) =>
            current is PhotosSuccess &&
            current.notice != null &&
            current != previous,
        listener: _listen,
        builder: (context, state) {
          final viewModel = context.read<PhotosViewModel>();
          final view = viewModel.view;
          return SalonShell(
            establishmentId: establishmentId,
            part: SalonPart.identity,
            canEdit: view == null
                ? null
                : view.canEditSalon || view.canEditStaff,
            locked: viewModel.busy,
            child: switch (state) {
              PhotosLoading() => const PhotosSkeleton(),
              PhotosFailure(:final failure) => IdentityFailureView(
                failure: failure,
                offlineMessage: AppLocalizations.of(context).photosOffline,
                onRetry: () => unawaited(viewModel.retry()),
              ),
              PhotosSuccess() => _PhotosBody(
                establishmentId: establishmentId,
                view: view!,
                state: state,
              ),
            },
          );
        },
      );
}

/// Loading: photos drawn in grey (DS-01).
class PhotosSkeleton extends StatelessWidget {
  const PhotosSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).photosLoading,
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.all(HoreliaSpacing.s20),
        child: Wrap(
          spacing: HoreliaSpacing.s16,
          runSpacing: HoreliaSpacing.s16,
          children: [
            for (var i = 0; i < 4; i++)
              const HSkeleton(
                width: photoTileWidth,
                height: photoTileHeight,
                borderRadius: HoreliaRadii.cardRadius,
              ),
          ],
        ),
      ),
    ),
  );
}

class _PhotosBody extends StatelessWidget {
  const _PhotosBody({
    required this.establishmentId,
    required this.view,
    required this.state,
  });

  final String establishmentId;
  final PhotosView view;
  final PhotosSuccess state;

  PhotosViewModel _viewModel(BuildContext context) =>
      context.read<PhotosViewModel>();

  List<PhotoServiceOption> _servicesOf(StaffPhotoSlot? staff) => [
    for (final service in view.photos.services)
      if (staff == null || staff.serviceIds.contains(service.serviceId))
        (id: service.serviceId, name: service.name),
  ];

  Future<void> _add(
    BuildContext context,
    PhotoTarget target,
    String title,
  ) async {
    final staff = view.staff;
    final sent = await showPhotoUpload(
      context,
      establishmentId: establishmentId,
      target: target,
      title: title,
      limits: view.photos.limits,
      services: _servicesOf(staff),
      staffName: staff?.name,
    );
    if (sent && context.mounted) await _viewModel(context).published();
  }

  Future<void> _edit(
    BuildContext context,
    CatalogPhoto photo,
    PhotoKind kind,
    bool canEdit,
  ) async {
    final viewModel = _viewModel(context);
    final result = await showPhotoEdit(
      context,
      photo: photo,
      portfolio: kind == PhotoKind.portfolio,
      canEdit: canEdit,
      services: _servicesOf(view.staff),
    );
    if (!context.mounted) return;
    switch (result) {
      case PhotoEditSave(:final details):
        await viewModel.saveDetails(photo, kind, details);
      case PhotoEditDelete():
        await _delete(context, photo);
      case null:
    }
  }

  Future<void> _delete(BuildContext context, CatalogPhoto photo) async {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = _viewModel(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: colors.scrim,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: HoreliaRadii.cardLgRadius,
        ),
        title: Text(
          l10n.photosDeleteTitle,
          style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
        ),
        content: Text(
          l10n.photosDeleteMessage,
          style: HoreliaTextStyles.body.copyWith(color: colors.ink),
        ),
        actions: [
          HButton.text(
            label: l10n.photosKeep,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          HButton.primary(
            label: l10n.photosDeleteConfirm,
            danger: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await viewModel.delete(photo);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final photos = view.photos;
    final busy = state.busy;
    final withPhoto = photos.services.where((s) => s.photo != null).length;
    final portfolioTotal = photos.team.fold<int>(
      0,
      (sum, staff) => sum + staff.portfolioCount,
    );
    final galleryCount = l10n.photosGalleryCount(
      photos.gallery.length,
      photos.limits.gallery,
    );
    final servicesCount = l10n.photosServicesCount(
      withPhoto,
      photos.services.length,
    );
    final sections = Wrap(
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s8,
      children: [
        for (final (section, label) in [
          (PhotoSection.gallery, '${l10n.photosGallery} · $galleryCount'),
          (PhotoSection.services, '${l10n.photosServices} · $servicesCount'),
          (
            PhotoSection.portfolio,
            l10n.photosChipLabel(
              l10n.photosPortfolio,
              l10n.photosPortfolioCount(portfolioTotal),
            ),
          ),
        ])
          HChip(
            label: label,
            selected: view.section == section,
            disabled: busy,
            onPressed: () =>
                unawaited(_viewModel(context).selectSection(section)),
          ),
      ],
    );
    final body = switch (view.section) {
      PhotoSection.gallery => _gallery(context),
      PhotoSection.services => _services(context),
      PhotoSection.portfolio => _portfolio(context),
    };
    final padding = wide ? HoreliaSpacing.s24 : HoreliaSpacing.s16;
    return SingleChildScrollView(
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
            establishmentId: establishmentId,
            photos: true,
            enabled: !busy,
          ),
          if (!view.canEditSalon && view.canEditStaff)
            Text(
              l10n.photosOnlyHers,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          // A professional has only her portfolio: no parts to choose.
          if (!photos.onlyHers) sections,
          if (state.failure case final failure?)
            HAlert(
              tone: HAlertTone.error,
              message: l10n.photoRefusalLine(failure, photos.limits),
              announce: true,
            ),
          ...body,
        ],
      ),
    );
  }

  /// The notices of the photos taken down, on top.
  List<Widget> _takenDown(BuildContext context, List<CatalogPhoto> list) {
    final l10n = AppLocalizations.of(context);
    return [
      for (final photo in list)
        if (photo.takenDown case final takenDown?)
          HAlert(
            tone: HAlertTone.error,
            icon: HoreliaIcons.noAccess,
            message: l10n.photoTakenDown(takenDown.reason),
            closing: l10n.photosTakenDownClient,
          ),
    ];
  }

  List<Widget> _gallery(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final photos = view.photos;
    final canEdit = view.canEditSalon && !state.busy;
    void add() => unawaited(
      _add(
        context,
        const PhotoTarget(kind: PhotoKind.gallery),
        l10n.photoNewGallery,
      ),
    );
    if (photos.gallery.isEmpty) {
      return [
        HCard(
          child: HStateView(
            icon: HoreliaIcons.image,
            title: l10n.photosGalleryEmptyTitle,
            message: l10n.photosGalleryEmptyMessage,
            actionLabel: view.canEditSalon ? l10n.photosAdd : null,
            onAction: canEdit ? add : null,
          ),
        ),
      ];
    }
    return [
      ..._takenDown(context, photos.gallery),
      _Grid(
        children: [
          for (final (index, photo) in photos.gallery.indexed)
            PhotoTile(
              photo: photo,
              caption: photo.description,
              canEdit: view.canEditSalon,
              enabled: canEdit,
              first: index == 0,
              last: index == photos.gallery.length - 1,
              onMove: (by) => unawaited(_viewModel(context).move(photo, by)),
              onEdit: () => unawaited(
                _edit(context, photo, PhotoKind.gallery, view.canEditSalon),
              ),
              onDelete: () => unawaited(_delete(context, photo)),
            ),
          if (view.canEditSalon && photos.galleryLeft > 0)
            _AddTile(
              spots: photos.galleryLeft,
              onPressed: canEdit ? add : null,
            ),
        ],
      ),
      if (view.canEditSalon)
        Text(
          l10n.photosOrderHint,
          style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
        ),
    ];
  }

  List<Widget> _services(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final services = view.photos.services;
    final canEdit = view.canEditSalon && !state.busy;
    if (services.isEmpty) {
      return [
        Text(
          l10n.photosServicesEmpty,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ];
    }
    return [
      ..._takenDown(context, [for (final service in services) ?service.photo]),
      HCard(
        child: Column(
          children: [
            for (final (index, service) in services.indexed) ...[
              if (index > 0) Divider(height: 1, color: colors.line),
              _SlotRow(
                photo: service.photo,
                title: service.name,
                subtitle: service.photo == null
                    ? l10n.photosServiceNoPhoto
                    : l10n.photosServiceOne,
                canEdit: view.canEditSalon,
                enabled: canEdit,
                onAdd: () => unawaited(
                  _add(
                    context,
                    PhotoTarget(
                      kind: PhotoKind.service,
                      serviceId: service.serviceId,
                    ),
                    l10n.photoNewService(service.name),
                  ),
                ),
                onOpen: service.photo == null
                    ? null
                    : () => unawaited(
                        _edit(
                          context,
                          service.photo!,
                          PhotoKind.service,
                          view.canEditSalon,
                        ),
                      ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  /// The photos of [member]: the ones read when she is shown.
  int _countOf(
    StaffPhotoSlot member,
    StaffPhotoSlot? shown,
    List<CatalogPhoto> portfolio,
  ) => member.staffMemberId == shown?.staffMemberId && !view.portfolioLoading
      ? portfolio.length
      : member.portfolioCount;

  List<Widget> _portfolio(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final team = view.photos.shownTeam;
    if (team.isEmpty) {
      return [
        Text(
          l10n.photosNoTeam,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ];
    }
    final staff = view.staff;
    final canEdit = view.canEditStaff && !state.busy;
    final limit = view.photos.limits.portfolio;
    final portfolio = view.portfolio;
    final chips = Wrap(
      spacing: HoreliaSpacing.s8,
      runSpacing: HoreliaSpacing.s8,
      children: [
        for (final member in team)
          HChip(
            label: l10n.photosChipLabel(
              member.name,
              l10n.photosPortfolioOf(_countOf(member, staff, portfolio), limit),
            ),
            selected: member.staffMemberId == staff?.staffMemberId,
            disabled: state.busy,
            onPressed: () => unawaited(
              _viewModel(context).selectStaff(member.staffMemberId),
            ),
          ),
      ],
    );
    if (staff == null) return [chips];
    void addWork() => unawaited(
      _add(
        context,
        PhotoTarget(
          kind: PhotoKind.portfolio,
          staffMemberId: staff.staffMemberId,
        ),
        l10n.photoNewPortfolio,
      ),
    );
    final Widget works;
    if (view.portfolioLoading) {
      works = const PhotosSkeleton();
    } else if (view.portfolioFailure case final failure?) {
      works = HAlert(
        tone: HAlertTone.error,
        message: l10n.photoRefusalLine(failure, view.photos.limits),
      );
    } else if (portfolio.isEmpty) {
      works = HCard(
        child: HStateView(
          icon: HoreliaIcons.image,
          title: l10n.photosPortfolioEmptyTitle(staff.name),
          message: l10n.photosPortfolioEmptyMessage,
          actionLabel: view.canEditStaff ? l10n.photosAdd : null,
          onAction: canEdit ? addWork : null,
        ),
      );
    } else {
      works = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s16,
        children: [
          ..._takenDown(context, portfolio),
          _Grid(
            children: [
              for (final (index, photo) in portfolio.indexed)
                PhotoTile(
                  photo: photo,
                  caption: [
                    ?view.photos.serviceName(photo.serviceId),
                    ?photo.title,
                  ].join(' · '),
                  canEdit: view.canEditStaff,
                  enabled: canEdit,
                  first: index == 0,
                  last: index == portfolio.length - 1,
                  onMove: (by) =>
                      unawaited(_viewModel(context).move(photo, by)),
                  onEdit: () => unawaited(
                    _edit(
                      context,
                      photo,
                      PhotoKind.portfolio,
                      view.canEditStaff,
                    ),
                  ),
                  onDelete: () => unawaited(_delete(context, photo)),
                ),
              if (view.canEditStaff && portfolio.length < limit)
                _AddTile(spots: limit - portfolio.length, onPressed: addWork),
            ],
          ),
        ],
      );
    }
    return [
      chips,
      HCard(
        child: _SlotRow(
          photo: staff.photo,
          title: l10n.photosStaffPhoto(staff.name),
          subtitle: staff.photo == null ? l10n.photosStaffPhotoNone : null,
          canEdit: view.canEditStaff,
          enabled: canEdit,
          onAdd: () => unawaited(
            _add(
              context,
              PhotoTarget(
                kind: PhotoKind.staff,
                staffMemberId: staff.staffMemberId,
              ),
              l10n.photoNewStaff(staff.name),
            ),
          ),
          onOpen: staff.photo == null
              ? null
              : () => unawaited(
                  _edit(
                    context,
                    staff.photo!,
                    PhotoKind.staff,
                    view.canEditStaff,
                  ),
                ),
        ),
      ),
      works,
    ];
  }
}

class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / photoTileWidth).floor().clamp(
        1,
        4,
      );
      final width =
          (constraints.maxWidth - HoreliaSpacing.s16 * (columns - 1)) / columns;
      return Wrap(
        spacing: HoreliaSpacing.s16,
        runSpacing: HoreliaSpacing.s16,
        children: [
          for (final child in children) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

/// A photo of the gallery or of the portfolio: the image with its caption,
/// "Tirada do ar" when the Horélia took it down, and the menu ("Mover para
/// a frente", "Mover para trás", "Editar", "Apagar foto").
class PhotoTile extends StatelessWidget {
  const PhotoTile({
    required this.photo,
    required this.canEdit,
    required this.enabled,
    required this.first,
    required this.last,
    required this.onMove,
    required this.onEdit,
    required this.onDelete,
    this.caption,
    super.key,
  });

  final CatalogPhoto photo;
  final String? caption;
  final bool canEdit;
  final bool enabled;
  final bool first;
  final bool last;
  final ValueChanged<int> onMove;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final described = photo.description?.trim().isNotEmpty ?? false
        ? photo.description!
        : l10n.photosNoDescription;
    final text = caption?.trim() ?? '';
    return Semantics(
      container: true,
      child: SizedBox(
        height: photoTileHeight,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Semantics(
              image: true,
              label: described,
              button: true,
              onTap: enabled || !canEdit ? onEdit : null,
              child: ExcludeSemantics(
                child: HPressable(
                  onPressed: enabled || !canEdit ? onEdit : null,
                  builder: (_, _) => CatalogImage(
                    photo: photo,
                    radius: HoreliaRadii.cardRadius,
                  ),
                ),
              ),
            ),
            if (text.isNotEmpty)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(HoreliaRadii.card),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colors.ink.withValues(alpha: 0),
                          colors.ink.withValues(alpha: 0.75),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        HoreliaSpacing.s10,
                        HoreliaSpacing.s20,
                        HoreliaSpacing.s10,
                        HoreliaSpacing.s8,
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.surface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (photo.takenDown != null)
              Positioned(
                left: HoreliaSpacing.s8,
                top: HoreliaSpacing.s8,
                child: HTag(
                  label: l10n.photosTakenDownTag,
                  tone: HTagTone.warning,
                  icon: HoreliaIcons.noAccess,
                ),
              ),
            if (canEdit)
              Positioned(
                right: 0,
                top: 0,
                child: PopupMenuButton<String>(
                  enabled: enabled,
                  tooltip: l10n.photosMenu(described),
                  color: colors.surface,
                  icon: Icon(HoreliaIcons.open, color: colors.surface),
                  onSelected: (action) => switch (action) {
                    'forward' => onMove(-1),
                    'back' => onMove(1),
                    'delete' => onDelete(),
                    _ => onEdit(),
                  },
                  itemBuilder: (_) => [
                    if (!first)
                      PopupMenuItem(
                        value: 'forward',
                        child: Text(l10n.photosMoveForward),
                      ),
                    if (!last)
                      PopupMenuItem(
                        value: 'back',
                        child: Text(l10n.photosMoveBack),
                      ),
                    PopupMenuItem(value: 'edit', child: Text(l10n.photosEdit)),
                    if (photo.takenDown == null)
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(l10n.photosDelete),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// "Adicionar foto" with the spots left.
class _AddTile extends StatelessWidget {
  const _AddTile({required this.spots, required this.onPressed});

  final int spots;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Semantics(
      button: true,
      label: '${l10n.photosAdd}, ${l10n.photosSpots(spots)}',
      excludeSemantics: true,
      child: HPressable(
        onPressed: onPressed,
        builder: (_, _) => Container(
          height: photoTileHeight,
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: HoreliaRadii.cardRadius,
            border: Border.all(color: colors.taupe),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: HoreliaSpacing.s4,
            children: [
              Icon(HoreliaIcons.add, color: colors.raspberry),
              Text(
                l10n.photosAdd,
                style: HoreliaTextStyles.label.copyWith(
                  color: colors.raspberry,
                ),
              ),
              Text(
                l10n.photosSpots(spots),
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A slot of one photo (a service, a professional): the image, what it is
/// and "Trocar" or "Adicionar".
class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.photo,
    required this.title,
    required this.canEdit,
    required this.enabled,
    required this.onAdd,
    this.subtitle,
    this.onOpen,
  });

  final CatalogPhoto? photo;
  final String title;
  final String? subtitle;
  final bool canEdit;
  final bool enabled;
  final VoidCallback onAdd;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: HoreliaSpacing.s8),
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Semantics(
            image: true,
            button: onOpen != null,
            label: photo?.description ?? title,
            onTap: onOpen,
            child: ExcludeSemantics(
              child: HPressable(
                onPressed: onOpen,
                builder: (_, _) =>
                    CatalogImage(photo: photo, width: 48, height: 48),
              ),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                if (photo?.takenDown != null)
                  HTag(
                    label: l10n.photosTakenDownTag,
                    tone: HTagTone.warning,
                    icon: HoreliaIcons.noAccess,
                  ),
              ],
            ),
          ),
          if (canEdit)
            Semantics(
              label:
                  '${photo == null ? l10n.photosAddShort : l10n.photosChange}'
                  ' · $title',
              button: true,
              excludeSemantics: true,
              onTap: enabled ? onAdd : null,
              child: HButton.text(
                label: photo == null ? l10n.photosAddShort : l10n.photosChange,
                onPressed: enabled ? onAdd : null,
              ),
            ),
        ],
      ),
    );
  }
}
