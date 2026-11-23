import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_state.dart';
import 'package:horelia_cliente/features/booking/ui/view_models/booking_view_model.dart';
import 'package:horelia_cliente/features/booking/ui/widgets/booking_pieces.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/views/service_detail_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// "Qual serviço?": "Agendar com {name}" came with no service, so she picks
/// one of what that professional does, and the booking goes on with her.
/// A service with options opens on its own screen to choose them.
class ServiceStep extends StatelessWidget {
  const ServiceStep({required this.state, super.key});

  final BookingPickService state;

  Future<void> _pick(
    BuildContext context,
    Service service, {
    bool open = false,
  }) async {
    final viewModel = context.read<BookingViewModel>();
    if (!open && !service.hasOptions) {
      await viewModel.chooseService(ServiceChoice(service: service));
      return;
    }
    final choice = await ServiceRoute(
      slug: state.place.slug,
      serviceId: service.id,
      $extra: ServiceDetailArgs(placeName: state.place.name),
    ).push<ServiceChoice>(context);
    if (choice != null) await viewModel.chooseService(choice);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s20,
        HoreliaSpacing.listMargin,
        HoreliaSpacing.s24,
      ),
      children: [
        BookingTitle(l10n.bookingPickServiceTitle),
        const SizedBox(height: HoreliaSpacing.s8),
        Text(
          l10n.bookingPickServiceLead(state.professional.name),
          style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
        ),
        const SizedBox(height: HoreliaSpacing.s16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: HoreliaSpacing.s8,
          children: [
            for (final service in state.services)
              HServiceCard(
                image: imageFromRef(service.imageRef),
                name: service.name,
                duration: formatDuration(l10n, service.durationMinutes),
                price: formatServicePrice(l10n, service),
                pricePrefix: servicePricePrefix(l10n, service),
                selected: false,
                toggleLabel: l10n.serviceAdd(service.name),
                onToggle: () => unawaited(_pick(context, service)),
                onOpen: () => unawaited(_pick(context, service, open: true)),
              ),
          ],
        ),
      ],
    );
  }
}
