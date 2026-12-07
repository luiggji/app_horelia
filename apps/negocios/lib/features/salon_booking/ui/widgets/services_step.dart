import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_negocios/features/salon_booking/domain/entities/booking.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_state.dart';
import 'package:horelia_negocios/features/salon_booking/ui/view_models/salon_booking_view_model.dart';
import 'package:horelia_negocios/features/salon_booking/ui/widgets/booking_frame.dart';
import 'package:horelia_negocios/features/services/ui/service_texts.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "R$ 85,00 · 1h30", or "a partir de R$ 180,00 · 2h".
String serviceLine(AppLocalizations l10n, BookableService service) {
  final price = service.price?.format();
  final shownPrice = price != null && service.priceFrom
      ? l10n.bookPriceFrom(price)
      : price;
  return [
    ?shownPrice,
    if (service.duration > Duration.zero)
      formatServiceDuration(service.duration),
  ].join(' · ');
}

/// NGW-21, the services and who does each one (US-080): up to five, the
/// option, the add-ons and the professional, or "Sem preferência" (owner
/// and management); a professional books only with herself.
class ServicesStep extends StatefulWidget {
  const ServicesStep({required this.flow, required this.wide, super.key});

  final BookingFlow flow;
  final bool wide;

  @override
  State<ServicesStep> createState() => _ServicesStepState();
}

class _ServicesStepState extends State<ServicesStep> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  static String _fold(String value) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final char in value.toLowerCase().split('')) {
      final index = from.indexOf(char);
      buffer.write(index < 0 ? char : to[index]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final flow = widget.flow;
    final viewModel = context.read<SalonBookingViewModel>();
    final chosen = {for (final line in flow.lines) line.service.id};
    final full = flow.lines.length >= BookingLine.maxLines;
    final services = [
      for (final service in flow.catalog.bookableServices)
        if (_query.trim().isEmpty ||
            _fold(service.name).contains(_fold(_query.trim())))
          service,
    ];
    final categories = <String, List<BookableService>>{};
    for (final service in services) {
      categories.putIfAbsent(service.category, () => []).add(service);
    }
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HSearchField(
          hintText: l10n.bookServicesSearch,
          clearLabel: l10n.bookServicesSearchClear,
          controller: _search,
          onChanged: (value) => setState(() => _query = value),
        ),
        for (final MapEntry(key: category, value: items)
            in categories.entries) ...[
          BookingOverline(category),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: HoreliaRadii.cardRadius,
              border: Border.all(color: colors.line),
            ),
            child: Column(
              children: [
                for (final (index, service) in items.indexed) ...[
                  if (index > 0) Divider(height: 1, color: colors.line),
                  _ServiceRow(
                    service: service,
                    selected: chosen.contains(service.id),
                    enabled: chosen.contains(service.id) || !full,
                    onChanged: () => viewModel.toggleService(service),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
    final lines = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: HoreliaSpacing.s16,
      children: [
        if (flow.lines.isEmpty)
          Text(
            l10n.bookServicesPick,
            style: HoreliaTextStyles.body.copyWith(color: colors.muted),
          ),
        for (final (index, line) in flow.lines.indexed)
          _LineCard(line: line, index: index, catalog: flow.catalog),
        if (full)
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.bookServicesMax,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          ),
      ],
    );
    return BookingCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.bookServicesTitle,
                    style: HoreliaTextStyles.headline.copyWith(
                      color: colors.plum,
                    ),
                  ),
                ),
              ),
              if (flow.lines.isNotEmpty)
                HTag(label: l10n.bookServicesCount(flow.lines.length)),
            ],
          ),
          const SizedBox(height: HoreliaSpacing.s4),
          Text(
            l10n.bookServicesHint,
            style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
          ),
          if (flow.catalog.onlyOwnAgenda) ...[
            const SizedBox(height: HoreliaSpacing.s4),
            Text(
              l10n.bookOnlyYou,
              style: HoreliaTextStyles.caption.copyWith(color: colors.muted),
            ),
          ],
          const SizedBox(height: HoreliaSpacing.s16),
          if (widget.wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s24,
              children: [
                Expanded(child: list),
                Expanded(child: lines),
              ],
            )
          else ...[
            lines,
            const SizedBox(height: HoreliaSpacing.s16),
            list,
          ],
        ],
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.service,
    required this.selected,
    required this.enabled,
    required this.onChanged,
  });

  final BookableService service;
  final bool selected;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final detail = serviceLine(l10n, service);
    final tap = enabled ? onChanged : null;
    return Semantics(
      checked: selected,
      enabled: enabled,
      label: [service.name, if (detail.isNotEmpty) detail].join(', '),
      excludeSemantics: true,
      onTap: tap,
      child: InkWell(
        onTap: tap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: HoreliaSizes.touchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: HoreliaSpacing.s16,
              vertical: HoreliaSpacing.s8,
            ),
            child: Row(
              spacing: HoreliaSpacing.s12,
              children: [
                HCheckbox(
                  value: selected,
                  semanticLabel: service.name,
                  onChanged: tap == null ? null : (_) => tap(),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: HoreliaTextStyles.body.copyWith(
                          color: enabled ? colors.ink : colors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (detail.isNotEmpty)
                        Text(
                          detail,
                          style: HoreliaTextStyles.caption.copyWith(
                            color: colors.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.line,
    required this.index,
    required this.catalog,
  });

  final BookingLine line;
  final int index;
  final BookingCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final viewModel = context.read<SalonBookingViewModel>();
    final service = line.service;
    final price = line.price?.format();
    final staff = [
      for (final person in service.staff)
        if (person.active &&
            (!catalog.onlyOwnAgenda || person.id == catalog.ownStaffMemberId))
          person,
    ];
    final inactive = service.staff
        .where((person) => person.id == line.staffMemberId && !person.active)
        .firstOrNull;
    return Container(
      padding: const EdgeInsets.all(HoreliaSpacing.s16),
      decoration: BoxDecoration(
        borderRadius: HoreliaRadii.cardRadius,
        border: Border.all(color: colors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.name,
                      style: HoreliaTextStyles.label.copyWith(
                        color: colors.plum,
                      ),
                    ),
                    Text(
                      [
                        ?line.variant?.name,
                        formatServiceDuration(line.duration),
                        ?price,
                      ].join(' · '),
                      style: HoreliaTextStyles.caption.copyWith(
                        color: colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              HIconButton(
                icon: HoreliaIcons.close,
                label: l10n.bookRemoveService(service.name),
                small: true,
                onPressed: () => viewModel.toggleService(service),
              ),
            ],
          ),
          if (service.variants.isNotEmpty) ...[
            BookingOverline(service.optionsTitle ?? l10n.bookOptionRequired),
            Wrap(
              spacing: HoreliaSpacing.s8,
              runSpacing: HoreliaSpacing.s8,
              children: [
                for (final option in service.variants)
                  HChip(
                    label: [option.name, ?option.price?.format()].join(' · '),
                    selected: option.id == line.variantId,
                    onPressed: () => viewModel.chooseVariant(index, option.id),
                  ),
              ],
            ),
            if (line.needsVariant)
              Padding(
                padding: const EdgeInsets.only(top: HoreliaSpacing.s4),
                child: Text(
                  l10n.bookOptionRequired,
                  style: HoreliaTextStyles.caption.copyWith(
                    color: colors.muted,
                  ),
                ),
              ),
          ],
          for (final addon in service.addons)
            Padding(
              padding: const EdgeInsets.only(top: HoreliaSpacing.s8),
              child: Row(
                spacing: HoreliaSpacing.s8,
                children: [
                  HCheckbox(
                    value: line.addonIds.contains(addon.id),
                    semanticLabel: addon.name,
                    onChanged: (_) => viewModel.toggleAddon(index, addon.id),
                  ),
                  Expanded(
                    child: Text(
                      [
                        addon.name,
                        if (addon.price != null) '+ ${addon.price!.format()}',
                        if (addon.duration != null)
                          formatServiceDuration(addon.duration!),
                      ].join(' · '),
                      style: HoreliaTextStyles.body.copyWith(color: colors.ink),
                    ),
                  ),
                ],
              ),
            ),
          BookingOverline(l10n.bookWho),
          Wrap(
            spacing: HoreliaSpacing.s8,
            runSpacing: HoreliaSpacing.s8,
            children: [
              if (catalog.canChooseNoPreference && staff.length > 1)
                HChip(
                  label: l10n.bookNoPreference,
                  selected: line.staffMemberId == null,
                  onPressed: () => viewModel.chooseStaff(index, null),
                ),
              for (final person in staff)
                HChip(
                  label: person.name,
                  selected: person.id == line.staffMemberId,
                  onPressed: () => viewModel.chooseStaff(index, person.id),
                ),
            ],
          ),
          if (inactive != null) ...[
            const SizedBox(height: HoreliaSpacing.s8),
            HAlert(
              tone: HAlertTone.error,
              message: l10n.bookStaffInactive(inactive.name),
            ),
          ],
        ],
      ),
    );
  }
}
