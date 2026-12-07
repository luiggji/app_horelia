import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/ui/view_models/client_note_view_model.dart';
import 'package:horelia_negocios/features/clients/ui/widgets/client_pieces.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The note of the salon (NGW-25-Observacao): 500 letters with the counter,
/// the notice of the copy (FR-040), who changed it last, saving that locks
/// the field, and "Salvar o meu" / "Ficar com o dela" when someone changed
/// it meanwhile.
class ClientNoteCard extends StatefulWidget {
  const ClientNoteCard({required this.canEdit, required this.zone, super.key});

  final bool canEdit;
  final EstablishmentTimeZone zone;

  @override
  State<ClientNoteCard> createState() => _ClientNoteCardState();
}

class _ClientNoteCardState extends State<ClientNoteCard> {
  late final TextEditingController _text = TextEditingController(
    text: context.read<ClientNoteViewModel>().state.text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<ClientNoteViewModel>();
    return BlocConsumer<ClientNoteViewModel, ClientNoteState>(
      listenWhen: (before, now) => before.text != now.text,
      listener: (context, note) {
        // The text changed from outside the field ("Desfazer", "Ficar com
        // o dela", saved).
        if (_text.text != note.text) _text.text = note.text;
      },
      builder: (context, note) {
        final read = note.read;
        final length = note.text.trim().length;
        final changed = note.changed;
        return ClientCard(
          title: l10n.clientNoteTitle,
          icon: HoreliaIcons.document,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (changed != null) ...[
                HAlert(
                  tone: HAlertTone.warning,
                  message: l10n.clientNoteChanged(changed.updatedByName ?? ''),
                  announce: true,
                ),
                const SizedBox(height: HoreliaSpacing.s8),
                Text(
                  l10n.clientNoteTheirs.toUpperCase(),
                  style: HoreliaTextStyles.overline.copyWith(
                    color: colors.muted,
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s4),
                Container(
                  padding: const EdgeInsets.all(HoreliaSpacing.s12),
                  decoration: BoxDecoration(
                    color: colors.offWhite,
                    borderRadius: HoreliaRadii.fieldRadius,
                    border: Border.all(color: colors.line),
                  ),
                  child: Text(
                    changed.body,
                    style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                  ),
                ),
                const SizedBox(height: HoreliaSpacing.s8),
              ],
              if (widget.canEdit)
                HTextField(
                  label: changed == null
                      ? l10n.clientNoteTitle
                      : l10n.clientNoteMine,
                  controller: _text,
                  enabled: !note.saving,
                  maxLines: 5,
                  helperText:
                      '${l10n.clientNoteHint} ${l10n.clientNoteCount(length)}',
                  errorText: note.tooLong
                      ? l10n.clientNoteTooLong(length - ClientNote.maxLength)
                      : null,
                  onChanged: viewModel.edit,
                )
              else
                Text(
                  read?.body ?? l10n.clientNoteEmpty,
                  style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                ),
              const SizedBox(height: HoreliaSpacing.s12),
              HAlert(
                icon: HoreliaIcons.privacy,
                message: l10n.clientNoteNotice,
              ),
              if (note.failure case final AppFailure failure) ...[
                const SizedBox(height: HoreliaSpacing.s8),
                HAlert(
                  tone: HAlertTone.error,
                  message: failure is NetworkFailure
                      ? l10n.clientNoteFailed
                      : salonBookingRefusalLine(l10n, failure),
                  announce: true,
                ),
              ],
              if (note.saved) ...[
                const SizedBox(height: HoreliaSpacing.s8),
                Semantics(
                  liveRegion: true,
                  child: HTag(
                    label: l10n.clientNoteSaved,
                    tone: HTagTone.success,
                    icon: HoreliaIcons.success,
                  ),
                ),
              ],
              if (widget.canEdit) ...[
                const SizedBox(height: HoreliaSpacing.s12),
                Wrap(
                  spacing: HoreliaSpacing.s8,
                  runSpacing: HoreliaSpacing.s8,
                  children: changed == null
                      ? [
                          HButton.primary(
                            label: note.saving
                                ? l10n.clientNoteSaving
                                : l10n.clientNoteSave,
                            size: HButtonSize.compact,
                            loading: note.saving,
                            onPressed: note.canSave ? viewModel.save : null,
                          ),
                          if (note.dirty)
                            HButton.text(
                              label: l10n.clientNoteUndo,
                              size: HButtonSize.compact,
                              onPressed: note.saving ? null : viewModel.undo,
                            ),
                        ]
                      : [
                          HButton.primary(
                            label: l10n.clientNoteKeepMine,
                            size: HButtonSize.compact,
                            loading: note.saving,
                            onPressed: note.saving || note.tooLong
                                ? null
                                : viewModel.keepMine,
                          ),
                          HButton.outline(
                            label: l10n.clientNoteKeepTheirs,
                            size: HButtonSize.compact,
                            onPressed: note.saving
                                ? null
                                : viewModel.keepTheirs,
                          ),
                        ],
                ),
              ],
              if (read != null) ...[
                const SizedBox(height: HoreliaSpacing.s8),
                Text(
                  l10n.clientNoteLastChange(
                    read.updatedByName ?? '',
                    '${formatInstantDay(l10n, read.updatedAt, widget.zone)}, '
                    '${formatInstant(read.updatedAt, widget.zone)}',
                  ),
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
