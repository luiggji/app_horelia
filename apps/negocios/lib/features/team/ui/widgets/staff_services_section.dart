import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/features/team/ui/team_texts.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_state.dart';
import 'package:horelia_negocios/features/team/ui/view_models/staff_member_view_model.dart';
import 'package:horelia_negocios/features/team/ui/widgets/staff_profile_section.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Serviços que ela faz" of NGW-10: the salon's services by category, each
/// with its price and duration, the same for any professional (FR-011).
/// Unmarking one with appointments passes by the sheet "O que muda" on
/// saving (FR-023).
class StaffServicesSection extends StatelessWidget {
  const StaffServicesSection({
    required this.form,
    required this.errors,
    required this.busy,
    super.key,
  });

  final StaffForm form;
  final Map<StaffField, String> errors;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<StaffMemberViewModel>();
    final services = form.services;
    final editable = form.canEdit && !busy;
    final code = errors[StaffField.services];
    return StaffSection(
      title: l10n.staffServicesSection,
      subtitle: l10n.staffServicesHint,
      errorText: code == null
          ? null
          : teamRefusalLine(l10n, ConflictFailure(code: code)),
      children: [
        if (services == null)
          Text(
            l10n.staffServicesUnavailable,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          )
        else if (services.isEmpty)
          Text(
            l10n.staffServicesEmpty,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        for (final category
            in services?.categories ?? const <ServiceCategory>[])
          if (category.services.isNotEmpty) ...[
            Row(
              spacing: HoreliaSpacing.s8,
              children: [
                Container(
                  width: HoreliaSpacing.s14,
                  height: HoreliaSizes.strokeProgress,
                  color: colors.plum,
                ),
                Semantics(
                  header: true,
                  child: Text(
                    category.niche.name,
                    style: HoreliaTextStyles.label.copyWith(color: colors.plum),
                  ),
                ),
              ],
            ),
            for (final service in category.services)
              _ServiceRow(
                service: service,
                value: form.serviceIds.contains(service.id),
                onChanged: editable
                    ? (_) => viewModel.toggleService(service.id)
                    : null,
              ),
          ],
      ],
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.value,
    required this.onChanged,
  });

  final SalonService service;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final summary = service.status == ServiceStatus.paused
        ? l10n.servicesPaused
        : [
            formatServicePrice(l10n, service),
            if (service.duration != null)
              formatServiceDuration(service.duration!),
          ].where((part) => part.isNotEmpty).join(' · ');
    return Row(
      spacing: HoreliaSpacing.s12,
      children: [
        HCheckbox(
          value: value,
          onChanged: onChanged,
          semanticLabel: '${service.name}, $summary',
        ),
        Expanded(
          child: ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: HoreliaTextStyles.label.copyWith(color: colors.ink),
                ),
                if (summary.isNotEmpty)
                  Text(
                    summary,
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
