import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/edit_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/erase_client_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/merge_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_pieces.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The line of a refused merge: until when the request waits, or from when
/// she can ask again; anything else is [salonBookingRefusalLine].
String mergeFailureLine(
  AppLocalizations l10n,
  MergeFailure failure,
  EstablishmentTimeZone zone,
) {
  final date = failure.date;
  final day = date == null ? null : formatInstantDay(l10n, date, zone);
  return switch (failure.failure) {
    ConflictFailure(code: ConflictCodes.mergeRequestOpen) when day != null =>
      l10n.clientMergePending(day),
    ConflictFailure(code: ConflictCodes.mergeRequestTooSoon) when day != null =>
      l10n.clientMergeDeclined(day),
    final AppFailure other => salonBookingRefusalLine(l10n, other),
  };
}

/// NGW-27, "Juntar" (US-086): the two records, what will be joined and
/// "Nada muda até ela aceitar". Closes when asked.
class MergeDialog extends StatelessWidget {
  const MergeDialog({required this.record, super.key});

  final SalonClientRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final merge = record.merge!;
    final other = merge.otherName ?? record.name ?? '';
    return BlocConsumer<MergeViewModel, MergeRequestState>(
      listenWhen: (_, now) => now is MergeDone,
      listener: (context, state) => Navigator.of(context).pop(state),
      builder: (context, state) {
        final sending = state is MergeSending;
        Widget box(String title, String name, List<String> lines) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(HoreliaSpacing.s12),
            decoration: BoxDecoration(
              borderRadius: HoreliaRadii.fieldRadius,
              border: Border.all(color: colors.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: HoreliaTextStyles.overline.copyWith(
                    color: colors.muted,
                  ),
                ),
                Text(
                  name,
                  style: HoreliaTextStyles.body.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                for (final line in lines)
                  Text(
                    line,
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
              ],
            ),
          ),
        );
        final visits = l10n.clientMergeVisits(record.stats.completed);
        final upcoming = l10n.clientMergeUpcoming(record.actions.upcomingCount);
        return ClientDialogFrame(
          title: l10n.clientMergeTitle(other),
          sending: sending,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: HoreliaSpacing.s8,
                children: [
                  box(l10n.clientMergeUnlinked, record.name ?? '', [
                    formatPhone(record.whatsappE164),
                    visits,
                    upcoming,
                  ]),
                  ExcludeSemantics(
                    child: Icon(
                      HoreliaIcons.open,
                      size: HoreliaSizes.iconSm,
                      color: colors.plum,
                    ),
                  ),
                  box(l10n.clientMergeLinked, other, [
                    formatPhone(record.whatsappE164),
                  ]),
                ],
              ),
              const SizedBox(height: HoreliaSpacing.s16),
              Text(
                l10n.clientMergeConfirm(other, visits, upcoming),
                style: HoreliaTextStyles.body.copyWith(color: colors.ink),
              ),
              const SizedBox(height: HoreliaSpacing.s12),
              HAlert(
                icon: HoreliaIcons.time,
                message: l10n.clientMergeDeadline,
              ),
              if (state case final MergeFailure failure) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                HAlert(
                  tone: HAlertTone.error,
                  message: mergeFailureLine(l10n, failure, record.zone),
                  announce: true,
                ),
              ],
              const SizedBox(height: HoreliaSpacing.s20),
              HButton.primary(
                label: l10n.clientMergeSubmit,
                expand: true,
                loading: sending,
                onPressed: sending || merge.otherClientId == null
                    ? null
                    : () => context.read<MergeViewModel>().request(
                        unlinkedClientId: record.id,
                        linkedClientId: merge.otherClientId!,
                      ),
              ),
              const SizedBox(height: HoreliaSpacing.s8),
              HButton.text(
                label: l10n.clientMergeNotNow,
                expand: true,
                onPressed: sending ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// NGW-27, "Apagar dados da cliente" (US-087, owner): how many
/// appointments to come will be cancelled, what goes and what stays
/// without a name. Closes when erased.
class EraseDialog extends StatelessWidget {
  const EraseDialog({required this.record, super.key});

  final SalonClientRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final upcoming = record.actions.upcomingCount;
    return BlocConsumer<EraseClientViewModel, EraseClientState>(
      listenWhen: (_, now) => now is EraseDone,
      listener: (context, state) => Navigator.of(context).pop(state),
      builder: (context, state) {
        final sending = state is EraseSending;
        Widget line(IconData icon, String text) => Container(
          padding: const EdgeInsets.all(HoreliaSpacing.s12),
          decoration: BoxDecoration(
            borderRadius: HoreliaRadii.fieldRadius,
            border: Border.all(color: colors.line),
          ),
          child: Row(
            spacing: HoreliaSpacing.s12,
            children: [
              Icon(icon, size: HoreliaSizes.iconMd, color: colors.plum),
              Expanded(
                child: Text(
                  text,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              ),
            ],
          ),
        );
        return ClientDialogFrame(
          title: l10n.clientEraseTitle(record.name ?? ''),
          sending: sending,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s8,
            children: [
              line(HoreliaIcons.calendar, l10n.clientEraseUpcoming(upcoming)),
              line(HoreliaIcons.delete, l10n.clientEraseGone),
              line(HoreliaIcons.kept, l10n.clientEraseKept),
              HAlert(
                tone: HAlertTone.warning,
                message: l10n.clientEraseIrreversible,
              ),
              if (state case EraseFailure(:final failure))
                HAlert(
                  tone: HAlertTone.error,
                  message: salonBookingRefusalLine(l10n, failure),
                  announce: true,
                ),
              const SizedBox(height: HoreliaSpacing.s12),
              HButton.primary(
                label: l10n.clientEraseSubmit(upcoming),
                danger: true,
                expand: true,
                loading: sending,
                onPressed: sending
                    ? null
                    : context.read<EraseClientViewModel>().erase,
              ),
              HButton.text(
                label: l10n.clientEraseKeep,
                expand: true,
                onPressed: sending ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Corrigir nome e celular" (FR-018): a record without the app, owner and
/// management. Closes with the record corrected.
class EditClientDialog extends StatefulWidget {
  const EditClientDialog({super.key});

  @override
  State<EditClientDialog> createState() => _EditClientDialogState();
}

class _EditClientDialogState extends State<EditClientDialog> {
  late final EditClientState _initial = context
      .read<EditClientViewModel>()
      .state;
  late final TextEditingController _name = TextEditingController(
    text: _initial.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: _initial.foreign ? _initial.phone : formatPhone(_initial.phone),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<EditClientViewModel>();
    return BlocConsumer<EditClientViewModel, EditClientState>(
      listenWhen: (before, now) => before.done == null && now.done != null,
      listener: (context, state) => Navigator.of(context).pop(state.done),
      builder: (context, state) {
        final sending = state.saving;
        return ClientDialogFrame(
          title: l10n.clientEditContact,
          sending: sending,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s12,
            children: [
              HTextField(
                label: l10n.bookNewClientName,
                controller: _name,
                enabled: !sending,
                textCapitalization: TextCapitalization.words,
                errorText: switch (state.nameError) {
                  null => null,
                  ValidationReason.required => l10n.bookNameRequired,
                  ValidationReason.tooLong => l10n.bookNameTooLong,
                  _ => l10n.bookRefusalInvalidClientName,
                },
                onChanged: viewModel.editName,
              ),
              HTextField(
                label: l10n.bookNewClientPhone,
                controller: _phone,
                enabled: !sending,
                keyboardType: TextInputType.phone,
                helperText: state.foreign
                    ? l10n.bookNewClientForeignHint
                    : null,
                errorText: state.phoneInUseBy != null
                    ? l10n.clientPhoneInUse(state.phoneInUseBy!)
                    : state.phoneError == null
                    ? null
                    : state.foreign
                    ? l10n.bookPhoneForeignInvalid
                    : l10n.bookPhoneInvalid,
                onChanged: viewModel.editPhone,
              ),
              HSwitchRow(
                label: l10n.bookNewClientForeign,
                value: state.foreign,
                onChanged: sending
                    ? null
                    : (value) => viewModel.setForeign(foreign: value),
              ),
              if (state.failure case final AppFailure failure)
                HAlert(
                  tone: HAlertTone.error,
                  message: salonBookingRefusalLine(l10n, failure),
                  announce: true,
                ),
              HButton.primary(
                label: l10n.clientEditSave,
                expand: true,
                loading: sending,
                onPressed: sending ? null : viewModel.save,
              ),
              HButton.text(
                label: l10n.clientEditCancel,
                expand: true,
                onPressed: sending ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        );
      },
    );
  }
}
