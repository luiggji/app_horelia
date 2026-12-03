import 'package:flutter/material.dart';
import 'package:horelia_negocios/features/schedule/domain/entities/salon_schedule.dart';
import 'package:horelia_negocios/features/schedule/ui/schedule_texts.dart';
import 'package:horelia_negocios/features/schedule/ui/widgets/schedule_widgets.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Widest the dialog grows.
const double closureDialogMaxWidth = 420;

/// "Lançar fechamento" (NGW-11-Folhas): the name and the days, in the
/// salon's calendar. Returns the closure typed, checked as far as the app
/// can (the database decides, and the sheet "O que muda" shows the
/// appointments in the way); null when she gives up.
Future<ClosureDraft?> showClosureDialog(BuildContext context) =>
    showDialog<ClosureDraft>(
      context: context,
      barrierColor: HoreliaColors.of(context).scrim,
      builder: (_) => const ClosureDialog(),
    );

class ClosureDialog extends StatefulWidget {
  const ClosureDialog({super.key});

  @override
  State<ClosureDialog> createState() => _ClosureDialogState();
}

class _ClosureDialogState extends State<ClosureDialog> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _from = TextEditingController();
  final TextEditingController _to = TextEditingController();
  Set<ClosureIssue> _issues = const {};
  bool _checked = false;

  @override
  void dispose() {
    _name.dispose();
    _from.dispose();
    _to.dispose();
    super.dispose();
  }

  ClosureDraft get _draft => ClosureDraft(
    startsOn: parseDateInput(_from.text),
    endsOn: parseDateInput(_to.text),
    note: _name.text.trim(),
  );

  void _changed(String _) {
    if (_checked) setState(() => _issues = _draft.issues());
  }

  void _submit() {
    final draft = _draft;
    final issues = draft.issues();
    if (issues.isNotEmpty) {
      setState(() {
        _checked = true;
        _issues = issues;
      });
      return;
    }
    Navigator.of(context).pop(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    String? endError() {
      if (_issues.contains(ClosureIssue.endMissing)) {
        return l10n.hoursDateMissing;
      }
      if (_issues.contains(ClosureIssue.endBeforeStart)) {
        return l10n.hoursClosureEndBefore;
      }
      if (_issues.contains(ClosureIssue.tooLong)) {
        return l10n.hoursClosureTooLong;
      }
      return null;
    }

    return Dialog(
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: HoreliaRadii.cardLgRadius,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: closureDialogMaxWidth),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(HoreliaSpacing.s24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s16,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        l10n.hoursClosureAdd,
                        style: HoreliaTextStyles.titleMd.copyWith(
                          color: colors.plum,
                        ),
                      ),
                    ),
                  ),
                  HIconButton(
                    icon: HoreliaIcons.close,
                    label: l10n.timeOffClose,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              HTextField(
                label: l10n.hoursClosureName,
                controller: _name,
                hintText: l10n.hoursClosureNameHint,
                textCapitalization: TextCapitalization.sentences,
                onChanged: _changed,
                errorText: _issues.contains(ClosureIssue.note)
                    ? l10n.hoursClosureNoteTooLong
                    : null,
              ),
              Wrap(
                spacing: HoreliaSpacing.s12,
                runSpacing: HoreliaSpacing.s12,
                children: [
                  SizedBox(
                    width: scheduleDateFieldWidth,
                    child: HTextField(
                      label: l10n.hoursClosureFrom,
                      controller: _from,
                      hintText: l10n.hoursDateHint,
                      leadingIcon: HoreliaIcons.calendar,
                      keyboardType: TextInputType.datetime,
                      onChanged: _changed,
                      errorText: _issues.contains(ClosureIssue.startMissing)
                          ? l10n.hoursDateMissing
                          : null,
                    ),
                  ),
                  SizedBox(
                    width: scheduleDateFieldWidth,
                    child: HTextField(
                      label: l10n.hoursClosureTo,
                      controller: _to,
                      hintText: l10n.hoursDateHint,
                      leadingIcon: HoreliaIcons.calendar,
                      keyboardType: TextInputType.datetime,
                      onChanged: _changed,
                      onSubmitted: (_) => _submit(),
                      errorText: endError(),
                    ),
                  ),
                ],
              ),
              Text(
                l10n.hoursClosureFormNote,
                style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
              ),
              HButton.primary(
                label: l10n.hoursClosureAdd,
                expand: true,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
