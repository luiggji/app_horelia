import 'package:horelia_negocios/features/services/domain/entities/salon_service.dart';
import 'package:horelia_negocios/l10n/gen/app_localizations.dart';

/// "50 min", "1h", "1h30", "2h".
String formatServiceDuration(Duration duration) {
  final minutes = duration.inMinutes;
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? '${hours}h'
      : '${hours}h${rest.toString().padLeft(2, '0')}';
}

/// "R$ 70,00", "a partir de R$ 180,00" or "Sob avaliação".
String formatServicePrice(AppLocalizations l10n, SalonService service) {
  final price = service.price;
  return switch (service.priceMode) {
    PriceMode.onEvaluation => l10n.servicesPriceOnEvaluation,
    _ when price == null => '',
    PriceMode.from => l10n.servicesPriceFrom(price.format()),
    PriceMode.fixed => price.format(),
  };
}

/// "R$ 70,00 · 50 min · Ana Paula": the line under the name in NGW-07.
String serviceSummary(AppLocalizations l10n, SalonService service) => [
  formatServicePrice(l10n, service),
  if (service.duration != null) formatServiceDuration(service.duration!),
  if (service.staff.isNotEmpty)
    service.staff.map((staff) => staff.displayName).join(', '),
].where((part) => part.isNotEmpty).join(' · ');
