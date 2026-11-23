import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/services_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The "Serviços" tab (CLI-20): the categories as chips, and under each
/// title the services with the button that adds them to the booking. The
/// chosen ones ([selection]) show the border and the check, with the time
/// and the price of what was chosen.
class ServicesTab extends StatelessWidget {
  const ServicesTab({
    required this.place,
    required this.selection,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  final Place place;
  final List<ServiceChoice> selection;

  /// Opens the screen of a service (CLI-21).
  final ValueChanged<Service> onOpen;

  /// Adds a service to the booking, or takes it out.
  final ValueChanged<Service> onToggle;

  ServiceChoice? _choiceOf(Service service) {
    for (final choice in selection) {
      if (choice.service.id == service.id) return choice;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<ServicesViewModel>();
    final accent = Color(place.identity.accentColor);
    return BlocBuilder<ServicesViewModel, ServicesState>(
      builder: (context, state) => switch (state) {
        ServicesInitial() || ServicesLoading() => const TabSkeleton(),
        ServicesEmpty() => TabMessage(
          icon: HoreliaIcons.calendar,
          title: l10n.servicesEmptyTitle,
          message: l10n.servicesEmptyMessage,
        ),
        ServicesFailure(:final failure) => TabMessage.failure(
          l10n,
          failure,
          onRetry: () => unawaited(viewModel.load()),
        ),
        final ServicesSuccess loaded => Padding(
          padding: const EdgeInsets.only(
            top: HoreliaSpacing.s8,
            bottom: HoreliaSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                container: true,
                label: l10n.servicesCategoriesLabel,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: HoreliaSpacing.listMargin,
                  ),
                  child: Row(
                    spacing: HoreliaSpacing.s8,
                    children: [
                      HChip(
                        label: l10n.servicesAll,
                        selected: loaded.category == null,
                        onPressed: () => viewModel.selectCategory(null),
                      ),
                      for (final category in loaded.categories)
                        HChip(
                          label: category,
                          selected: loaded.category == category,
                          onPressed: () => viewModel.selectCategory(category),
                        ),
                    ],
                  ),
                ),
              ),
              for (final (category, services) in loaded.groups)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    HoreliaSpacing.listMargin,
                    HoreliaSpacing.s12,
                    HoreliaSpacing.listMargin,
                    0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: HoreliaSpacing.s8,
                    children: [
                      HCategoryTitle(title: category, accent: accent),
                      for (final service in services)
                        _card(l10n, service, _choiceOf(service)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }

  Widget _card(AppLocalizations l10n, Service service, ServiceChoice? choice) =>
      HServiceCard(
        image: imageFromRef(service.imageRef),
        name: service.name,
        duration: formatDuration(
          l10n,
          choice?.durationMinutes ?? service.durationMinutes,
        ),
        // Once chosen, the card tells the price of what was chosen.
        price: choice != null && choice.isComplete
            ? choice.price.format()
            : formatServicePrice(l10n, service),
        pricePrefix: choice != null && choice.isComplete
            ? null
            : servicePricePrefix(l10n, service),
        selected: choice != null,
        toggleLabel: choice != null
            ? l10n.serviceRemove(service.name)
            : l10n.serviceAdd(service.name),
        onToggle: () => onToggle(service),
        onOpen: () => onOpen(service),
      );
}
