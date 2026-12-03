import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/schedule/ui/schedule_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Pieces shared by the hours (NGW-11) and time off (NGW-12) screens.

/// Width of a time field ("09:00").
const double scheduleTimeFieldWidth = 104;

/// Width of a date field ("24/12/2026").
const double scheduleDateFieldWidth = 176;

/// Width of the column beside the week (closures and holidays).
const double scheduleSideWidth = 340;

/// Widest a state view (empty, error) grows.
const double scheduleStateMaxWidth = 420;

/// Widest the content grows.
const double scheduleMaxWidth = 1080;

/// A short field for a time `HH:MM`, as on the boards: no label above, the
/// [semanticLabel] for screen readers, red when [error].
class ScheduleTimeField extends StatefulWidget {
  const ScheduleTimeField({
    required this.value,
    required this.semanticLabel,
    required this.onChanged,
    this.error = false,
    this.enabled = true,
    super.key,
  });

  final String value;
  final String semanticLabel;
  final ValueChanged<String> onChanged;
  final bool error;
  final bool enabled;

  @override
  State<ScheduleTimeField> createState() => _ScheduleTimeFieldState();
}

class _ScheduleTimeFieldState extends State<ScheduleTimeField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );
  final FocusNode _focus = FocusNode();

  @override
  void didUpdateWidget(ScheduleTimeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A range removed above, or "Descartar mudanças": show what the draft
    // holds, unless she is typing here.
    if (widget.value != _controller.text && !_focus.hasFocus) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    OutlineInputBorder border(Color color, {bool strong = false}) =>
        OutlineInputBorder(
          borderRadius: HoreliaRadii.fieldRadius,
          borderSide: BorderSide(
            color: color,
            width: strong ? HoreliaSizes.strokeEmphasis : 1,
          ),
        );
    return SizedBox(
      width: scheduleTimeFieldWidth,
      child: Semantics(
        label: widget.semanticLabel,
        textField: true,
        child: TextField(
          controller: _controller,
          focusNode: _focus,
          enabled: widget.enabled,
          keyboardType: TextInputType.datetime,
          textInputAction: TextInputAction.next,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9:]')),
            LengthLimitingTextInputFormatter(5),
          ],
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
          onChanged: widget.onChanged,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: widget.enabled ? colors.surface : colors.offWhite,
            hintText: AppLocalizations.of(context).timeOffTimeHint,
            hintStyle: HoreliaTextStyles.bodyLg.copyWith(color: colors.muted),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.s14,
              vertical: HoreliaSpacing.s14,
            ),
            border: border(colors.taupe),
            enabledBorder: border(widget.error ? colors.error : colors.taupe),
            disabledBorder: border(colors.line),
            focusedBorder: border(
              widget.error ? colors.error : colors.raspberry,
              strong: true,
            ),
          ),
        ),
      ),
    );
  }
}

/// A warning in red under a field, with its icon.
class ScheduleFieldError extends StatelessWidget {
  const ScheduleFieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s6,
        children: [
          Icon(
            HoreliaIcons.warning,
            size: HoreliaSizes.iconSm,
            color: colors.error,
          ),
          Expanded(
            child: Text(
              message,
              style: HoreliaTextStyles.caption.copyWith(color: colors.error),
            ),
          ),
        ],
      ),
    );
  }
}

/// A white card with a title and an optional line under it.
class ScheduleCard extends StatelessWidget {
  const ScheduleCard({
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return HCard(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s12,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s4,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: HoreliaTextStyles.titleSm.copyWith(color: colors.plum),
                ),
              ),
              ?trailing,
            ],
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          child,
        ],
      ),
    );
  }
}

/// The title of a screen with the salon's zone written under it (R15).
class ScheduleHeader extends StatelessWidget {
  const ScheduleHeader({
    required this.title,
    required this.zone,
    this.action,
    super.key,
  });

  final String title;
  final EstablishmentTimeZone zone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: HoreliaSpacing.s12,
      runSpacing: HoreliaSpacing.s12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: HoreliaSpacing.s4,
          children: [
            Semantics(
              header: true,
              child: Text(
                title,
                style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: HoreliaSpacing.s6,
              children: [
                Icon(
                  HoreliaIcons.time,
                  size: HoreliaSizes.iconSm,
                  color: colors.muted,
                ),
                Flexible(
                  child: Text(
                    l10n.hoursTimeZone(zoneLabel(l10n, zone)),
                    style: HoreliaTextStyles.caption.copyWith(
                      color: colors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        ?action,
      ],
    );
  }
}

/// Centers a state view (empty, error) in the space of the screen.
class ScheduleCentered extends StatelessWidget {
  const ScheduleCentered({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(HoreliaSpacing.s20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: scheduleStateMaxWidth),
        child: child,
      ),
    ),
  );
}

/// Skeleton rows while the screen reads.
class ScheduleLoading extends StatelessWidget {
  const ScheduleLoading({required this.label, super.key});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    excludeSemantics: true,
    child: ListView(
      padding: const EdgeInsets.all(HoreliaSpacing.s24),
      children: [
        for (var i = 0; i < 5; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: HoreliaSpacing.s16),
            child: Row(
              spacing: HoreliaSpacing.s16,
              children: [
                HSkeleton(width: 96),
                Expanded(child: HSkeleton(height: 40)),
              ],
            ),
          ),
      ],
    ),
  );
}
