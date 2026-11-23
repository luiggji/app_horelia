import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:horelia_core/horelia_core.dart';

part 'service.freezed.dart';

/// How the price of a service is told.
enum PriceMode {
  /// One price.
  fixed,

  /// It varies; the price shown is the lowest ("a partir de").
  from,

  /// The salon sets it after seeing the client.
  onRequest,
}

/// One way of doing a service that changes its time and price, such as the
/// hair length of a "Progressiva". The client chooses exactly one.
@freezed
abstract class ServiceOption with _$ServiceOption {
  const factory ServiceOption({
    required String id,
    required String name,
    required int durationMinutes,
    required Money price,
  }) = _ServiceOption;
}

/// Something extra the client can add to a service, such as a "Hidratação".
@freezed
abstract class ServiceAddOn with _$ServiceAddOn {
  const factory ServiceAddOn({
    required String id,
    required String name,

    /// The time it adds.
    required int durationMinutes,

    /// What it adds to the price.
    required Money price,
  }) = _ServiceAddOn;
}

/// A service of a place (spec 002, data-model.md; CLI-20, CLI-21).
@freezed
abstract class Service with _$Service {
  const factory Service({
    required String id,
    required String placeId,

    /// The type of service it belongs to: "Cabelo".
    required String category,
    required String name,
    required String description,
    required PriceMode priceMode,

    /// The price, or the lowest one when [priceMode] is [PriceMode.from].
    required Money price,
    required int durationMinutes,

    /// Its small photo: an asset path or a URL.
    required String imageRef,

    /// The large photo of its own screen; the small one when null.
    String? coverRef,

    /// What the large photo shows, for screen readers.
    String? coverDescription,

    /// The question the options answer: "Escolha o comprimento".
    String? optionsTitle,
    @Default(<ServiceOption>[]) List<ServiceOption> options,
    @Default(<ServiceAddOn>[]) List<ServiceAddOn> addOns,

    /// What to do before coming: "venha com o cabelo lavado e sem creme."
    String? preparation,

    /// The salon confirms the booking by hand instead of at once.
    @Default(false) bool requiresApproval,
  }) = _Service;

  const Service._();

  /// Whether the client has to choose one of [options] before booking it.
  bool get hasOptions => options.isNotEmpty;
}

/// A service as the client wants it: the option and the extras chosen.
@freezed
abstract class ServiceChoice with _$ServiceChoice {
  const factory ServiceChoice({
    required Service service,

    /// The chosen one of the service's options; null when it has none or
    /// none was chosen yet.
    String? optionId,
    @Default(<String>[]) List<String> addOnIds,
  }) = _ServiceChoice;

  const ServiceChoice._();

  /// The choice a booking link carried (see [code]), among [services].
  /// Null when the service is not there; unknown options and extras are
  /// left out.
  static ServiceChoice? fromCode(String code, Iterable<Service> services) {
    final parts = code.split(_separator);
    final service = services.where((item) => item.id == parts.first);
    if (service.isEmpty) return null;
    final found = service.first;
    final option = parts.length > 1 ? parts[1] : '';
    return ServiceChoice(
      service: found,
      optionId: found.options.any((item) => item.id == option) ? option : null,
      addOnIds: [
        for (final id in parts.skip(2))
          if (found.addOns.any((item) => item.id == id)) id,
      ],
    );
  }

  static const String _separator = '~';

  /// The chosen option, if any.
  ServiceOption? get option {
    for (final item in service.options) {
      if (item.id == optionId) return item;
    }
    return null;
  }

  /// The chosen extras, in the order of the service.
  List<ServiceAddOn> get addOns => [
    for (final item in service.addOns)
      if (addOnIds.contains(item.id)) item,
  ];

  /// Whether nothing is left to choose: a service with options needs one.
  bool get isComplete => !service.hasOptions || option != null;

  /// What it costs as chosen.
  Money get price =>
      (option?.price ?? service.price) +
      Money.sum(addOns.map((item) => item.price));

  /// How long it takes as chosen.
  int get durationMinutes =>
      (option?.durationMinutes ?? service.durationMinutes) +
      addOns.fold(0, (total, item) => total + item.durationMinutes);

  /// The choice in one word, for the address of the booking:
  /// `<service>~<option>~<extra>~<extra>`. Ids never contain `~`.
  String get code => addOnIds.isEmpty && optionId == null
      ? service.id
      : [service.id, optionId ?? '', ...addOnIds].join(_separator);
}

/// The totals of what the client chose to book (CLI-20 seleção).
extension ServiceChoices on Iterable<ServiceChoice> {
  /// The sum of the prices.
  Money get totalPrice => Money.sum(map((choice) => choice.price));

  /// The sum of the times.
  int get totalMinutes =>
      fold(0, (total, choice) => total + choice.durationMinutes);

  /// Whether [serviceId] is among them.
  bool hasService(String serviceId) =>
      any((choice) => choice.service.id == serviceId);
}
