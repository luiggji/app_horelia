import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_draft.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_avatar.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// A card of the form with its title.
class StaffSection extends StatelessWidget {
  const StaffSection({
    required this.title,
    required this.children,
    this.subtitle,
    this.trailing,
    this.errorText,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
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
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s8,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s4,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      style: HoreliaTextStyles.titleSm.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                ],
              ),
              ?trailing,
            ],
          ),
          if (errorText != null)
            Semantics(
              liveRegion: true,
              child: Text(
                errorText!,
                style: HoreliaTextStyles.caption.copyWith(color: colors.error),
              ),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// "Perfil público" of NGW-10: the name (only the owner changes it), the
/// short specialty, the specialties and the presentation, each with what
/// the database takes counted. The photo is changed in "Fotos" (NGW-15).
class StaffProfileSection extends StatefulWidget {
  const StaffProfileSection({
    required this.form,
    required this.errors,
    required this.busy,
    super.key,
  });

  final StaffForm form;
  final Map<StaffField, String> errors;
  final bool busy;

  @override
  State<StaffProfileSection> createState() => _StaffProfileSectionState();
}

class _StaffProfileSectionState extends State<StaffProfileSection> {
  late final TextEditingController _name;
  late final TextEditingController _roleShort;
  late final TextEditingController _roleLong;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    final draft = widget.form.draft;
    _name = TextEditingController(text: draft.displayName);
    _roleShort = TextEditingController(text: draft.roleShort);
    _roleLong = TextEditingController(text: draft.roleLong);
    _bio = TextEditingController(text: draft.bio);
  }

  @override
  void dispose() {
    for (final controller in [_name, _roleShort, _roleLong, _bio]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<StaffMemberViewModel>();
    final form = widget.form;
    final draft = form.draft;
    final editable = form.canEditProfile && !widget.busy;
    String? error(StaffField field) {
      final code = widget.errors[field];
      return code == null
          ? null
          : teamRefusalLine(l10n, ConflictFailure(code: code));
    }

    String counted(String? hint, String text, int max) =>
        [?hint, l10n.staffCounter(text.characters.length, max)].join(' · ');

    final name = form.canEdit
        ? HTextField(
            label: l10n.staffDisplayName,
            controller: _name,
            enabled: editable,
            textCapitalization: TextCapitalization.words,
            errorText: error(StaffField.displayName),
            helperText: counted(
              null,
              draft.displayName,
              StaffTextLimits.displayName,
            ),
            onChanged: viewModel.setDisplayName,
          )
        : null;
    final roleShort = HTextField(
      label: l10n.staffRoleShort,
      controller: _roleShort,
      enabled: editable,
      textCapitalization: TextCapitalization.sentences,
      errorText: error(StaffField.roleShort),
      helperText: counted(null, draft.roleShort, StaffTextLimits.roleShort),
      onChanged: viewModel.setRoleShort,
    );
    return StaffSection(
      title: l10n.staffProfileSection,
      children: [
        Row(
          spacing: HoreliaSpacing.s16,
          children: [
            StaffAvatar(
              name: draft.displayName.isEmpty ? '?' : draft.displayName,
              url: form.member?.photo?.smallUrl,
              size: 72,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s4,
                children: [
                  Text(
                    l10n.staffPhoto,
                    style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                  ),
                  Text(
                    l10n.staffPhotoHint,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                  // Her photo is changed in NGW-15, with the declaration.
                  if (form.member case final member? when form.canEditProfile)
                    HButton.text(
                      label: l10n.staffPhotoChange,
                      leadingIcon: HoreliaIcons.image,
                      size: HButtonSize.compact,
                      onPressed: widget.busy
                          ? null
                          : () => PhotosRoute(
                              establishmentId: viewModel.establishmentId,
                              kind: 'portfolio',
                              staff: member.id,
                            ).go(context),
                    ),
                ],
              ),
            ),
          ],
        ),
        _Pair(first: name, second: roleShort),
        HTextField(
          label: l10n.staffRoleLong,
          controller: _roleLong,
          enabled: editable,
          textCapitalization: TextCapitalization.sentences,
          errorText: error(StaffField.roleLong),
          helperText: counted(
            l10n.staffRoleLongHint,
            draft.roleLong,
            StaffTextLimits.roleLong,
          ),
          onChanged: viewModel.setRoleLong,
        ),
        HTextField(
          label: l10n.staffBio,
          controller: _bio,
          enabled: editable,
          maxLines: 4,
          textCapitalization: TextCapitalization.sentences,
          errorText: error(StaffField.bio),
          helperText: counted(
            l10n.staffBioHint,
            draft.bio,
            StaffTextLimits.bio,
          ),
          onChanged: viewModel.setBio,
        ),
      ],
    );
  }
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
