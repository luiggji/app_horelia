import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/l10n/failure_messages.dart';
import 'package:horelia_negocios/app/l10n/formatters.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/salon_booking/ui/booking_texts.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/client_picker_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// NGW-20, the client: the search in the records of the salon, or
/// "Cliente nova" with the name and the phone (US-080, US-081).
class ClientStep extends StatelessWidget {
  const ClientStep({required this.flow, super.key});

  final BookingFlow flow;

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<ClientPickerViewModel, ClientPickerState>(
        listenWhen: (before, now) =>
            now.chosen != null && before.chosen == null,
        listener: (context, picker) {
          final chosen = picker.chosen!;
          context.read<SalonBookingViewModel>().chooseClient(
            chosen.contact,
            isNew: !chosen.existing,
          );
          context.read<ClientPickerViewModel>().taken();
        },
        builder: (context, picker) => picker.creating
            ? _NewClient(picker: picker)
            : _Search(picker: picker, flow: flow),
      );
}

class _Search extends StatefulWidget {
  const _Search({required this.picker, required this.flow});

  final ClientPickerState picker;
  final BookingFlow flow;

  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  late final TextEditingController _query = TextEditingController(
    text: widget.picker.query,
  );

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final picker = widget.picker;
    final viewModel = context.read<ClientPickerViewModel>();
    final Widget results = switch (picker.status) {
      ClientSearchStatus.loading => Semantics(
        label: l10n.bookClientSearching,
        child: const Column(
          spacing: HoreliaSpacing.s8,
          children: [
            HSkeleton(height: 64),
            HSkeleton(height: 64),
            HSkeleton(height: 64),
          ],
        ),
      ),
      ClientSearchStatus.failure => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: HoreliaSpacing.s8,
        children: [
          HAlert(
            tone: HAlertTone.error,
            message: failureLine(l10n, picker.failure!),
            announce: true,
          ),
          HButton.outline(
            label: l10n.retry,
            size: HButtonSize.compact,
            onPressed: viewModel.retry,
          ),
        ],
      ),
      ClientSearchStatus.empty => Semantics(
        liveRegion: true,
        child: Text(
          picker.query.trim().length >= 2
              ? l10n.bookClientNoResult
              : l10n.bookClientNone,
          style: HoreliaTextStyles.body.copyWith(color: colors.muted),
        ),
      ),
      ClientSearchStatus.success => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BookingOverline(l10n.bookClientCount(picker.results.length)),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: HoreliaRadii.cardRadius,
              border: Border.all(color: colors.line),
            ),
            child: Column(
              children: [
                for (final (index, client) in picker.results.indexed) ...[
                  if (index > 0) Divider(height: 1, color: colors.line),
                  _ClientRow(
                    client: client,
                    zone: widget.flow.catalog.zone,
                    selected: client.id == widget.flow.client?.id,
                    onPressed: () => viewModel.choose(client),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    };
    return BookingCard(
      title: l10n.bookClientTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.bookClientHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          HSearchField(
            hintText: l10n.bookClientSearch,
            clearLabel: l10n.bookClientSearchClear,
            controller: _query,
            onChanged: viewModel.search,
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          results,
          const SizedBox(height: HoreliaSpacing.s16),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: HoreliaSpacing.s12,
            runSpacing: HoreliaSpacing.s8,
            children: [
              Text(
                l10n.bookClientNotFound,
                style: HoreliaTextStyles.body.copyWith(color: colors.muted),
              ),
              HButton.outline(
                label: l10n.bookNewClient,
                size: HButtonSize.compact,
                leadingIcon: HoreliaIcons.add,
                onPressed: viewModel.startNew,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ClientRow extends StatelessWidget {
  const _ClientRow({
    required this.client,
    required this.zone,
    required this.selected,
    required this.onPressed,
  });

  final SalonClient client;
  final EstablishmentTimeZone zone;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final phone = formatPhone(client.whatsappE164);
    final app = client.hasApp ? l10n.clientHasApp : l10n.clientNoApp;
    final last = client.lastVisitAt == null
        ? l10n.bookClientNeverCame
        : formatDayMonth(l10n, SalonDate.of(client.lastVisitAt!, zone));
    return Semantics(
      button: true,
      selected: selected,
      label: [
        client.name,
        if (phone.isNotEmpty) phone,
        app,
        '${l10n.bookClientLastVisit}: $last',
      ].join(', '),
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: selected
            ? colors.babyPink.withValues(alpha: 0.4)
            : Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: HoreliaSizes.touchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: HoreliaSpacing.s16,
                vertical: HoreliaSpacing.s12,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Narrow (a phone): the last visit goes under the name.
                  final narrow = constraints.maxWidth < 420;
                  final visit = Column(
                    crossAxisAlignment: narrow
                        ? CrossAxisAlignment.start
                        : CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.bookClientLastVisit,
                        style: HoreliaTextStyles.caption.copyWith(
                          color: colors.muted,
                        ),
                      ),
                      Text(
                        last,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                  return Row(
                    spacing: HoreliaSpacing.s12,
                    children: [
                      _Initials(name: client.name),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: HoreliaSpacing.s2,
                          children: [
                            Text(
                              client.name,
                              style: HoreliaTextStyles.body.copyWith(
                                color: colors.ink,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (phone.isNotEmpty)
                              Text(
                                phone,
                                style: HoreliaTextStyles.caption.copyWith(
                                  color: colors.muted,
                                ),
                              ),
                            HTag(
                              label: app,
                              tone: client.hasApp
                                  ? HTagTone.highlight
                                  : HTagTone.neutral,
                            ),
                            if (narrow) visit,
                          ],
                        ),
                      ),
                      if (!narrow) visit,
                      HRadioMark(selected: selected),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.babyPink,
          shape: BoxShape.circle,
        ),
        padding: const EdgeInsets.all(HoreliaSpacing.s4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            initialsOf(name),
            style: HoreliaTextStyles.label.copyWith(color: colors.plum),
          ),
        ),
      ),
    );
  }
}

class _NewClient extends StatefulWidget {
  const _NewClient({required this.picker});

  final ClientPickerState picker;

  @override
  State<_NewClient> createState() => _NewClientState();
}

class _NewClientState extends State<_NewClient> {
  late final TextEditingController _name = TextEditingController(
    text: widget.picker.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.picker.phone,
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _nameError(AppLocalizations l10n, ValidationReason? reason) =>
      switch (reason) {
        null => null,
        ValidationReason.required => l10n.bookNameRequired,
        ValidationReason.tooLong => l10n.bookNameTooLong,
        _ => l10n.bookRefusalInvalidClientName,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final picker = widget.picker;
    final viewModel = context.read<ClientPickerViewModel>();
    final sending = picker.submitting;
    final existing = picker.existing;
    return BookingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: HLink(
              label: l10n.bookNewClientBackToSearch,
              icon: HoreliaIcons.back,
              onPressed: sending ? null : viewModel.cancelNew,
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s8),
          Semantics(
            header: true,
            child: Text(
              l10n.bookNewClient,
              style: HoreliaTextStyles.headline.copyWith(color: colors.plum),
            ),
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            l10n.bookNewClientIntro,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          HTextField(
            label: l10n.bookNewClientName,
            controller: _name,
            enabled: !sending,
            textCapitalization: TextCapitalization.words,
            autofillHints: const [AutofillHints.name],
            helperText: l10n.bookNameCount(picker.name.length),
            errorText: _nameError(l10n, picker.nameError),
            onChanged: viewModel.editName,
          ),
          const SizedBox(height: HoreliaSpacing.s12),
          HTextField(
            label: l10n.bookNewClientPhone,
            controller: _phone,
            enabled: !sending,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumber],
            hintText: picker.foreign ? '+351 912 345 678' : '(43) 99999-9999',
            helperText: picker.foreign ? l10n.bookNewClientForeignHint : null,
            errorText: picker.phoneError == null
                ? null
                : picker.foreign
                ? l10n.bookPhoneForeignInvalid
                : l10n.bookPhoneInvalid,
            onChanged: viewModel.editPhone,
            onSubmitted: (_) => viewModel.create(),
          ),
          HSwitchRow(
            label: l10n.bookNewClientForeign,
            value: picker.foreign,
            onChanged: sending
                ? null
                : (value) => viewModel.setForeign(foreign: value),
          ),
          if (existing != null) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            HAlert(
              tone: HAlertTone.warning,
              message: l10n.bookPhoneExists(existing.contact.name ?? ''),
              announce: true,
            ),
            const SizedBox(height: HoreliaSpacing.s8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: HButton.outline(
                label: l10n.bookUseExisting,
                size: HButtonSize.compact,
                onPressed: viewModel.useExisting,
              ),
            ),
          ],
          if (picker.createFailure case final AppFailure failure) ...[
            const SizedBox(height: HoreliaSpacing.s12),
            HAlert(
              tone: HAlertTone.error,
              message: salonBookingRefusalLine(l10n, failure),
              announce: true,
            ),
          ],
          const SizedBox(height: HoreliaSpacing.s16),
          HAlert(
            icon: HoreliaIcons.privacy,
            message: l10n.bookNewClientResponsibility,
          ),
          const SizedBox(height: HoreliaSpacing.s16),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: HButton.primary(
              label: l10n.bookNewClientCreate,
              loading: sending,
              onPressed: sending ? null : viewModel.create,
            ),
          ),
        ],
      ),
    );
  }
}
