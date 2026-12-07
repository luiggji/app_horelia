import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/di/injector.dart';
import 'package:horelia_negocios/app/router/app_router.dart';
import 'package:horelia_negocios/app/widgets/salon_shell.dart';
import 'package:horelia_negocios/app/widgets/unsaved_changes_guard.dart';
import 'package:horelia_negocios/features/salon_changes/ui/widgets/change_preview_sheet.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/week_hours.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/team/domain/entities/staff_member.dart';
import 'package:horelia_negocios/features/team/domain/use_cases/deactivate_staff_member.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_avatar.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_profile_section.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_schedule_section.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_services_section.dart';
import 'package:horelia_negocios/features/team_access/ui/widgets/staff_access_block.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Width of the column beside the form.
const double staffSideWidth = 340;

/// Widest the form grows.
const double staffFormMaxWidth = 1080;

/// The tabs of the record of a professional, for the owner.
enum StaffTab { profile, services, schedule, portfolio }

/// NGW-10, a professional (`NGW-10-*`): the public profile, the services she
/// does, the work schedule of the week ("Igual ao horário do salão") and
/// the way to the portfolio (NGW-15), inside the guard of unsaved changes;
/// deactivating passes by the sheet "O que muda" (NGW-16), reactivating
/// respects the plan, and a deactivated one can have her personal data
/// erased ("não dá para desfazer"). The professional herself sees only her
/// profile and her time off (FR-007).
class StaffMemberPage extends StatelessWidget {
  const StaffMemberPage({
    required this.establishmentId,
    this.staffMemberId,
    super.key,
  });

  final String establishmentId;

  /// Null for a new professional.
  final String? staffMemberId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<StaffMemberViewModel>(
        param1: (
          establishmentId: establishmentId,
          staffMemberId: staffMemberId,
        ),
      );
      unawaited(viewModel.open());
      return viewModel;
    },
    child: _StaffMemberScreen(establishmentId: establishmentId),
  );
}

class _StaffMemberScreen extends StatefulWidget {
  const _StaffMemberScreen({required this.establishmentId});

  final String establishmentId;

  @override
  State<_StaffMemberScreen> createState() => _StaffMemberScreenState();
}

class _StaffMemberScreenState extends State<_StaffMemberScreen> {
  /// Grows when the fields must be filled again from the draft: on opening,
  /// after an action of the header and on "Descartar mudanças".
  int _generation = 0;
  StaffTab _tab = StaffTab.profile;
  String? _savedName;

  /// The sheet tells "salvo" itself when it reached nothing.
  bool _viaSheet = false;

  StaffMemberViewModel get _viewModel => context.read<StaffMemberViewModel>();

  void _toTeam() =>
      TeamRoute(establishmentId: widget.establishmentId).go(context);

  EstablishmentTimeZone get _zone =>
      _viewModel.form?.zone ?? EstablishmentTimeZone.saoPaulo;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final form = _viewModel.form;
    if (form == null || _viewModel.busy) return;
    _savedName = form.draft.displayName.trim();
    final change = _viewModel.pendingChange;
    if (change == null) {
      await _viewModel.save();
      return;
    }
    final name = form.member?.displayName ?? _savedName ?? '';
    _viaSheet = true;
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: change,
      commit: _viewModel.save,
      zone: _zone,
      texts: ChangePreviewTexts(
        title: l10n.staffSavePreviewTitle(name),
        intro: l10n.staffSavePreviewIntro,
        confirmLabel: l10n.staffSave,
        doneTitle: l10n.staffSavedDoneTitle(name),
        directMessage: l10n.staffSavedToast,
      ),
    );
    _viaSheet = false;
  }

  Future<void> _deactivate(StaffMember member) async {
    final l10n = AppLocalizations.of(context);
    await showChangePreview(
      context,
      establishmentId: widget.establishmentId,
      change: DeactivateStaffMember.change(member.id),
      commit: _viewModel.deactivate,
      zone: _zone,
      texts: ChangePreviewTexts(
        title: l10n.teamDeactivateTitle(member.displayName),
        intro: l10n.staffDeactivatePreview,
        confirmLabel: l10n.teamDeactivate,
        doneTitle: l10n.teamDeactivatedTitle(member.displayName),
        directMessage: l10n.teamDeactivatedToast(member.displayName),
        danger: true,
      ),
    );
  }

  Future<void> _erase(StaffMember member) async {
    final colors = HoreliaColors.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: colors.scrim,
      builder: (_) => EraseStaffDataDialog(member: member),
    );
    if (confirmed != true || !mounted) return;
    await _viewModel.erase();
  }

  Future<void> _showLimit(PlanUsage plan) async {
    final colors = HoreliaColors.of(context);
    await showDialog<void>(
      context: context,
      barrierColor: colors.scrim,
      builder: (_) => PlanLimitDialog(plan: plan),
    );
    if (mounted) _viewModel.dismissLimit();
  }

  void _listen(BuildContext context, StaffMemberState state) {
    final l10n = AppLocalizations.of(context);
    switch (state) {
      case StaffMemberNotAllowed():
        _toTeam();
        HToast.show(context, message: l10n.staffOnlyOwner);
      case StaffMemberCreated(:final staffMemberId):
        // After this frame: the guard of unsaved changes lets go first.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          StaffMemberRoute(
            establishmentId: widget.establishmentId,
            staffMemberId: staffMemberId,
          ).go(context);
        });
        HToast.show(context, message: l10n.staffCreatedToast(_savedName ?? ''));
      case StaffMemberEditing(:final form, :final notice, :final limit):
        setState(() => _generation++);
        final name = form.member?.displayName ?? '';
        if (limit && form.team.plan != null) {
          unawaited(_showLimit(form.team.plan!));
        }
        final message = switch (notice) {
          StaffNotice.saved when !_viaSheet => l10n.staffSavedToast,
          StaffNotice.reactivated => l10n.teamReactivatedToast(name),
          StaffNotice.erased => l10n.staffErasedToast(name),
          _ => null,
        };
        if (message != null) HToast.show(context, message: message);
      case StaffMemberLoading() || StaffMemberFailure() || StaffMemberSaving():
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<StaffMemberViewModel, StaffMemberState>(
        listener: _listen,
        listenWhen: (previous, current) =>
            current is StaffMemberNotAllowed ||
            current is StaffMemberCreated ||
            (current is StaffMemberEditing &&
                (previous is! StaffMemberEditing ||
                    current.notice != null ||
                    (current.limit && !previous.limit))),
        builder: (context, state) {
          final form = _viewModel.form;
          final busy = state is StaffMemberSaving;
          return SalonShell(
            establishmentId: widget.establishmentId,
            part: SalonPart.team,
            canEdit: form?.canEdit,
            locked: busy,
            child: UnsavedChangesGuard(
              dirty: _viewModel.dirty || busy,
              child: switch (state) {
                StaffMemberLoading() ||
                StaffMemberNotAllowed() ||
                StaffMemberCreated() => const _StaffLoading(),
                StaffMemberFailure(:final failure) => _StaffFailure(
                  failure: failure,
                  onBack: _toTeam,
                ),
                StaffMemberEditing() || StaffMemberSaving() => _StaffBody(
                  key: ValueKey('staff-$_generation'),
                  establishmentId: widget.establishmentId,
                  form: form!,
                  state: state,
                  busy: busy,
                  tab: _tab,
                  onTab: (tab) => setState(() => _tab = tab),
                  onBack: _toTeam,
                  onSave: () => unawaited(_save()),
                  onDiscard: () {
                    _viewModel.discard();
                    setState(() => _generation++);
                  },
                  onDeactivate: (member) => unawaited(_deactivate(member)),
                  onReactivate: () => unawaited(_viewModel.reactivate()),
                  onErase: (member) => unawaited(_erase(member)),
                ),
              },
            ),
          );
        },
      );
}

class _StaffLoading extends StatelessWidget {
  const _StaffLoading();

  @override
  Widget build(BuildContext context) => Center(
    child: HBrandLoader(
      semanticLabel: AppLocalizations.of(context).staffLoading,
    ),
  );
}

class _StaffFailure extends StatelessWidget {
  const _StaffFailure({required this.failure, required this.onBack});

  final AppFailure failure;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<StaffMemberViewModel>();
    final (icon, title, message) = switch (failure) {
      NotFoundFailure() => (
        HoreliaIcons.help,
        l10n.staffNotFoundTitle,
        l10n.staffNotFoundMessage,
      ),
      NetworkFailure() => (
        HoreliaIcons.offline,
        l10n.errorOfflineTitle,
        l10n.staffOfflineMessage,
      ),
      _ => (
        HoreliaIcons.error,
        l10n.errorGenericTitle,
        l10n.errorGenericMessage,
      ),
    };
    final notFound = failure is NotFoundFailure;
    return TeamCentered(
      child: HStateView(
        icon: icon,
        title: title,
        message: message,
        actionLabel: notFound ? l10n.staffBackToTeam : l10n.previewRetry,
        onAction: notFound ? onBack : () => unawaited(viewModel.retry()),
        secondaryLabel: notFound ? null : l10n.staffBackToTeam,
        onSecondary: notFound ? null : onBack,
      ),
    );
  }
}

class _StaffBody extends StatelessWidget {
  const _StaffBody({
    required this.establishmentId,
    required this.form,
    required this.state,
    required this.busy,
    required this.tab,
    required this.onTab,
    required this.onBack,
    required this.onSave,
    required this.onDiscard,
    required this.onDeactivate,
    required this.onReactivate,
    required this.onErase,
    super.key,
  });

  final String establishmentId;
  final StaffForm form;
  final StaffMemberState state;
  final bool busy;
  final StaffTab tab;
  final ValueChanged<StaffTab> onTab;
  final VoidCallback onBack;
  final VoidCallback onSave;
  final VoidCallback onDiscard;
  final ValueChanged<StaffMember> onDeactivate;
  final VoidCallback onReactivate;
  final ValueChanged<StaffMember> onErase;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final wide = HAgendaScale.isWide(context);
    final member = form.member;
    final editing = state is StaffMemberEditing
        ? state as StaffMemberEditing
        : null;
    final errors = editing?.errors ?? const <StaffField, String>{};
    final failure = editing?.failure;
    final tabs = [
      StaffTab.profile,
      StaffTab.services,
      if (!form.isNew) ...[StaffTab.schedule, StaffTab.portfolio],
    ];
    final current = form.canEdit && tabs.contains(tab) ? tab : StaffTab.profile;
    void timeOff() => TimeOffRoute(
      establishmentId: establishmentId,
      staff: member!.id,
    ).go(context);
    void portfolio() => PhotosRoute(
      establishmentId: establishmentId,
      kind: 'portfolio',
      staff: member!.id,
    ).go(context);

    final actions = <Widget>[
      if (member != null && form.team.canManageTimeOff && member.active)
        HButton.text(
          label: form.own ? l10n.staffMyTimeOff : l10n.staffSeeTimeOff,
          leadingIcon: HoreliaIcons.calendar,
          size: HButtonSize.compact,
          onPressed: busy ? null : timeOff,
        ),
      if (member != null && form.canEdit && member.active)
        HButton.outline(
          label: l10n.teamDeactivate,
          size: HButtonSize.compact,
          danger: true,
          onPressed: busy ? null : () => onDeactivate(member),
        ),
      if (member != null && form.canEdit && !member.active) ...[
        if (!member.dataErased)
          HButton.outline(
            label: l10n.staffErase,
            leadingIcon: HoreliaIcons.delete,
            size: HButtonSize.compact,
            onPressed: busy ? null : () => onErase(member),
          ),
        HButton.primary(
          label: l10n.teamReactivate,
          leadingIcon: HoreliaIcons.refresh,
          size: HButtonSize.compact,
          loading: busy,
          onPressed: busy ? null : onReactivate,
        ),
      ],
    ];
    final title = Wrap(
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (member != null)
          StaffAvatar(
            name: member.displayName,
            url: member.photo?.smallUrl,
            size: 48,
          ),
        Semantics(
          header: true,
          child: Text(
            form.own
                ? l10n.staffMyProfile
                : member?.displayName ?? l10n.staffNewTitle,
            style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
          ),
        ),
        if (member != null && member.active)
          HTag(label: l10n.teamStatusActive, tone: HTagTone.success),
        if (member != null && !member.active)
          HTag(label: l10n.teamStatusInactive, tone: HTagTone.neutral),
        if (member?.access == StaffAccess.noAccess)
          HTag(
            label: l10n.teamNoAccess,
            tone: HTagTone.neutral,
            icon: HoreliaIcons.noAccess,
          ),
      ],
    );
    final notices = [
      if (member != null && !member.active)
        HAlert(
          tone: HAlertTone.warning,
          icon: HoreliaIcons.userRemoved,
          lead: l10n.staffInactiveLead(member.displayName),
          message: l10n.staffInactiveMessage,
        ),
      if (member?.dataErasedAt case final erasedAt?)
        HAlert(
          lead: l10n.teamDataErased(formatSalonDay(erasedAt, form)),
          message: l10n.staffDataErasedMessage,
        ),
      if (!form.canEditProfile) HAlert(message: l10n.teamReadOnlyHint),
      if (failure != null &&
          !(failure is ConflictFailure &&
              failure.code == ConflictCodes.staffLimitReached))
        HAlert(
          tone: HAlertTone.error,
          message: teamRefusalLine(l10n, failure),
          announce: true,
        ),
    ];

    final profile = StaffProfileSection(form: form, errors: errors, busy: busy);
    final List<Widget> main;
    final List<Widget> side;
    if (!form.canEdit) {
      main = [profile, if (form.own) _SetByOwner(form: form)];
      side = [if (member != null) _HowClientSees(member: member)];
    } else {
      main = switch (current) {
        StaffTab.profile => [profile],
        StaffTab.services => [
          StaffServicesSection(form: form, errors: errors, busy: busy),
        ],
        StaffTab.schedule => [
          StaffScheduleSection(form: form, errors: errors, busy: busy),
        ],
        StaffTab.portfolio => [
          _PortfolioCard(member: member!, onOpen: busy ? null : portfolio),
        ],
      };
      side = switch (current) {
        StaffTab.profile => [
          if (member != null) ...[
            _HowClientSees(member: member),
            _PortfolioCard(member: member, onOpen: busy ? null : portfolio),
            // Spec 010 (T083): access to Horélia Negócios, for the owner.
            StaffAccessBlock(
              establishmentId: establishmentId,
              staffMemberId: member.id,
            ),
          ],
        ],
        StaffTab.services => [const _BeforeSave()],
        StaffTab.schedule => [
          SalonHoursCard(
            form: form,
            onChangeHours: busy
                ? null
                : () =>
                      HoursRoute(establishmentId: establishmentId).go(context),
          ),
        ],
        StaffTab.portfolio => const [],
      };
    }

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
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s8,
            children: [
              Semantics(
                label: l10n.staffBackSemantic,
                button: true,
                excludeSemantics: true,
                onTap: busy ? null : onBack,
                child: HButton.text(
                  label: l10n.staffBack,
                  leadingIcon: HoreliaIcons.back,
                  onPressed: busy ? null : onBack,
                ),
              ),
              if (actions.isNotEmpty)
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s8,
                  children: actions,
                ),
            ],
          ),
          title,
          const SizedBox(height: HoreliaSpacing.s16),
          for (final notice in notices) ...[
            notice,
            const SizedBox(height: HoreliaSpacing.s12),
          ],
          if (form.canEdit) ...[
            HTabs(
              labels: [for (final t in tabs) _tabLabel(l10n, t)],
              currentIndex: tabs.indexOf(current),
              semanticLabel: l10n.staffTabsSemantic,
              onSelected: (index) => onTab(tabs[index]),
            ),
            const SizedBox(height: HoreliaSpacing.s16),
          ],
          if (wide && side.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: staffFormMaxWidth),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: HoreliaSpacing.s24,
                children: [
                  Expanded(child: _Column(children: main)),
                  SizedBox(
                    width: staffSideWidth,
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
    final canSave = form.canEditProfile || form.canEdit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: content),
        if (canSave)
          StaffSaveBar(
            dirty: form.dirty || form.isNew,
            showUnsaved: form.dirty,
            busy: busy,
            onSave: onSave,
            onDiscard: onDiscard,
          ),
      ],
    );
  }

  static String _tabLabel(AppLocalizations l10n, StaffTab tab) => switch (tab) {
    StaffTab.profile => l10n.staffTabProfile,
    StaffTab.services => l10n.staffTabServices,
    StaffTab.schedule => l10n.staffTabSchedule,
    StaffTab.portfolio => l10n.staffTabPortfolio,
  };
}

/// "12/01/2026", a day of the salon's calendar (its zone when known).
String formatSalonDay(DateTime instant, StaffForm form) {
  final local = ZonedDateTime.fromUtc(instant, form.zone);
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(local.day)}/${two(local.month)}/${local.year}';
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

class _HowClientSees extends StatelessWidget {
  const _HowClientSees({required this.member});

  final StaffMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final role = [?member.roleShort]
        .where((part) => part.trim().isNotEmpty)
        .join(' · ');
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Text(
            l10n.staffHowClientSees,
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          Row(
            spacing: HoreliaSpacing.s12,
            children: [
              StaffAvatar(
                name: member.displayName,
                url: member.photo?.smallUrl,
                size: 48,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.displayName,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.ink,
                      ),
                    ),
                    if (role.isNotEmpty)
                      Text(
                        role,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (!member.active)
            Text(
              l10n.staffHiddenWhileInactive,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
        ],
      ),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  const _PortfolioCard({required this.member, required this.onOpen});

  final StaffMember member;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.staffPortfolioTitle,
              style: HoreliaTextStyles.label.copyWith(color: colors.plum),
            ),
          ),
          Text(
            l10n.staffPortfolioCount(member.portfolioCount ?? 0),
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
          HButton.outline(
            label: l10n.staffPortfolioOpen,
            leadingIcon: HoreliaIcons.image,
            size: HButtonSize.compact,
            onPressed: onOpen,
          ),
        ],
      ),
    );
  }
}

class _BeforeSave extends StatelessWidget {
  const _BeforeSave();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          Text(
            l10n.staffBeforeSaveTitle,
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
          Text(
            l10n.staffBeforeSaveBody,
            style: HoreliaTextStyles.caption.copyWith(color: colors.ink),
          ),
        ],
      ),
    );
  }
}

/// "Definidos pela dona": what the professional sees and does not change.
class _SetByOwner extends StatelessWidget {
  const _SetByOwner({required this.form});

  final StaffForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final names = [
      for (final service in form.services?.all ?? const <SalonService>[])
        if (form.serviceIds.contains(service.id)) service.name,
    ];
    final days = [
      for (final weekday in Weekdays.boardOrder)
        if (form.weekInitial?.isOpen(weekday) ?? false)
          weekdayLabel(l10n, weekday),
    ];
    Widget row(String label, String value) => Semantics(
      container: true,
      child: Row(
        spacing: HoreliaSpacing.s12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                Text(
                  value,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            HoreliaIcons.noAccess,
            size: HoreliaSizes.iconSm,
            color: colors.muted,
            semanticLabel: l10n.staffSetByOwnerLock,
          ),
        ],
      ),
    );
    return HCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.staffSetByOwner,
              style: HoreliaTextStyles.titleSm.copyWith(color: colors.plum),
            ),
          ),
          row(
            l10n.staffMyServices,
            names.isEmpty ? l10n.staffServicesNoneSelected : names.join(', '),
          ),
          Divider(height: 1, color: colors.line),
          row(
            l10n.staffMySchedule,
            days.isEmpty ? l10n.staffScheduleNone : days.join(', '),
          ),
        ],
      ),
    );
  }
}

/// The bar at the bottom of the form: "Mudanças não salvas", "Descartar
/// mudanças" and "Salvar".
class StaffSaveBar extends StatelessWidget {
  const StaffSaveBar({
    required this.dirty,
    required this.showUnsaved,
    required this.busy,
    required this.onSave,
    required this.onDiscard,
    super.key,
  });

  /// Something to save.
  final bool dirty;

  /// Something typed and not saved.
  final bool showUnsaved;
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
            if (showUnsaved) ...[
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
                    l10n.staffUnsaved,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ],
              ),
              HButton.text(
                label: l10n.staffDiscard,
                onPressed: busy ? null : onDiscard,
              ),
            ],
            HButton.primary(
              label: l10n.staffSave,
              loading: busy,
              onPressed: busy || !dirty ? null : onSave,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Apagar os dados pessoais de Juliana?" (NGW-10-Apagar): what goes, and
/// that it cannot be undone. True to erase.
class EraseStaffDataDialog extends StatelessWidget {
  const EraseStaffDataDialog({required this.member, super.key});

  final StaffMember member;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    Widget line(String text) => Row(
      spacing: HoreliaSpacing.s12,
      children: [
        Icon(
          HoreliaIcons.delete,
          size: HoreliaSizes.iconSm,
          color: colors.error,
        ),
        Expanded(
          child: Text(
            text,
            style: HoreliaTextStyles.body.copyWith(color: colors.ink),
          ),
        ),
      ],
    );
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        l10n.staffEraseTitle(member.displayName),
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s12,
            children: [
              line(l10n.staffErasePhoto),
              line(l10n.staffEraseTexts),
              line(l10n.staffErasePortfolio(member.portfolioCount ?? 0)),
              HAlert(
                tone: HAlertTone.warning,
                lead: l10n.staffEraseWarnLead,
                message: l10n.staffEraseWarnMessage,
              ),
            ],
          ),
        ),
      ),
      actions: [
        HButton.text(
          label: l10n.staffEraseBack,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        HButton.primary(
          label: l10n.staffEraseButton,
          danger: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}

/// "Seu plano está no limite": reactivating did not fit the plan.
class PlanLimitDialog extends StatelessWidget {
  const PlanLimitDialog({required this.plan, super.key});

  final PlanUsage plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final texts = planLimitTexts(l10n, plan);
    return AlertDialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      title: Text(
        l10n.staffLimitTitle,
        style: HoreliaTextStyles.titleMd.copyWith(color: colors.plum),
      ),
      content: Text(
        '${texts.lead} ${texts.message}',
        style: HoreliaTextStyles.body.copyWith(color: colors.ink),
      ),
      actions: [
        HButton.primary(
          label: l10n.previewUnderstood,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
