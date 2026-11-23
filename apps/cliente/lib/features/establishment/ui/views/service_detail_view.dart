import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/failure_messages.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/service.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/service_detail_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// What the profile hands to the screen of a service: the name of the place
/// and how the service is in the booking, when it is there.
@immutable
class ServiceDetailArgs {
  const ServiceDetailArgs({this.placeName, this.chosen});

  final String? placeName;
  final ServiceChoice? chosen;
}

/// The screen of one service (CLI-21): photo, what it is, the option the
/// client has to choose, the extras and what to do before coming. It pops
/// with the `ServiceChoice` when she adds it to the booking; opened by a
/// link, with no screen below, it goes to the profile of the place with it.
class ServiceDetailView extends StatelessWidget {
  const ServiceDetailView({
    required this.serviceId,
    this.slug,
    this.args = const ServiceDetailArgs(),
    super.key,
  });

  final String serviceId;

  /// The place of the service, of `/places/<slug>/services/<serviceId>`.
  final String? slug;
  final ServiceDetailArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        getIt<ServiceDetailViewModel>(param1: serviceId, param2: args.chosen),
    child: ServiceDetailContent(slug: slug, placeName: args.placeName),
  );
}

class ServiceDetailContent extends StatefulWidget {
  const ServiceDetailContent({
    this.slug,
    this.placeName,
    this.loadOnOpen = true,
    super.key,
  });

  /// Where to go when there is no screen below this one.
  final String? slug;
  final String? placeName;

  /// Asks for the service as the screen opens. The page goldens turn it off
  /// to show a given state.
  final bool loadOnOpen;

  @override
  State<ServiceDetailContent> createState() => _ServiceDetailContentState();
}

class _ServiceDetailContentState extends State<ServiceDetailContent> {
  ServiceDetailViewModel get _viewModel =>
      context.read<ServiceDetailViewModel>();

  @override
  void initState() {
    super.initState();
    if (widget.loadOnOpen) unawaited(_viewModel.load());
  }

  /// The profile of the place, for when a link opened this screen and there
  /// is nothing below it. [choice] goes into the booking there.
  void _goToPlace({ServiceChoice? choice}) {
    final slug = widget.slug;
    if (slug == null) {
      const DiscoverRoute().go(context);
    } else {
      PlaceRoute(slug: slug, $extra: choice).go(context);
    }
  }

  void _back() => context.canPop() ? context.pop() : _goToPlace();

  void _add(ServiceChoice choice) => context.canPop()
      ? Navigator.of(context).pop(choice)
      : _goToPlace(choice: choice);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return BlocBuilder<ServiceDetailViewModel, ServiceDetailState>(
      builder: (context, state) => switch (state) {
        ServiceDetailInitial() || ServiceDetailLoading() => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _back),
          body: const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            child: TabSkeleton(cardHeight: 168, cards: 2),
          ),
        ),
        ServiceDetailFailure(:final failure) => Scaffold(
          backgroundColor: colors.offWhite,
          appBar: HTopBar.inner(title: '', onBack: _back),
          body: Center(
            child: SingleChildScrollView(child: _failure(l10n, failure)),
          ),
        ),
        final ServiceDetailSuccess loaded => _page(l10n, colors, loaded),
      },
    );
  }

  Widget _failure(AppLocalizations l10n, AppFailure failure) {
    final missing = failure is NotFoundFailure;
    final text = failureMessage(l10n, failure);
    return HStateView(
      icon: missing ? HoreliaIcons.search : text.icon,
      title: missing ? l10n.serviceNotFoundTitle : text.title,
      message: missing ? l10n.serviceNotFoundMessage : text.message,
      actionLabel: missing ? null : l10n.tryAgain,
      onAction: missing ? null : () => unawaited(_viewModel.load()),
    );
  }

  Widget _page(
    AppLocalizations l10n,
    HoreliaColors colors,
    ServiceDetailSuccess state,
  ) {
    final choice = state.choice;
    final service = choice.service;
    final price = choice.price.format();
    final place = widget.placeName;
    return Scaffold(
      backgroundColor: colors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Cover(service: service, backLabel: l10n.back, onBack: _back),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                HoreliaSpacing.s20,
                0,
                HoreliaSpacing.s20,
                HoreliaSpacing.s24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      service.name,
                      style: HoreliaTextStyles.titleLg.copyWith(
                        color: colors.plum,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    place == null
                        ? service.category
                        : l10n.serviceSubtitle(service.category, place),
                    style: HoreliaTextStyles.body.copyWith(color: colors.muted),
                  ),
                  const SizedBox(height: HoreliaSpacing.s8),
                  Text(
                    service.description,
                    style: HoreliaTextStyles.bodyLg.copyWith(color: colors.ink),
                  ),
                  if (service.hasOptions) ...[
                    const SizedBox(height: HoreliaSpacing.s20),
                    BlockTitle(
                      title: service.optionsTitle ?? service.name,
                      note: l10n.serviceRequired,
                    ),
                    const SizedBox(height: HoreliaSpacing.s8),
                    HListGroup(
                      children: [
                        for (final option in service.options)
                          HOptionRow(
                            label: option.name,
                            detail: formatDuration(
                              l10n,
                              option.durationMinutes,
                            ),
                            value: option.price.format(),
                            selected: choice.optionId == option.id,
                            onPressed: () => _viewModel.selectOption(option.id),
                          ),
                      ],
                    ),
                  ],
                  if (service.addOns.isNotEmpty) ...[
                    const SizedBox(height: HoreliaSpacing.s20),
                    BlockTitle(
                      title: l10n.serviceAddOns,
                      note: l10n.serviceOptional,
                    ),
                    const SizedBox(height: HoreliaSpacing.s8),
                    HListGroup(
                      children: [
                        for (final addOn in service.addOns)
                          HOptionRow(
                            kind: HOptionKind.check,
                            label: addOn.name,
                            detail: formatDuration(l10n, addOn.durationMinutes),
                            value: l10n.serviceAddOnPrice(addOn.price.format()),
                            selected: choice.addOnIds.contains(addOn.id),
                            onPressed: () => _viewModel.toggleAddOn(addOn.id),
                          ),
                      ],
                    ),
                  ],
                  if (service.preparation != null) ...[
                    const SizedBox(height: HoreliaSpacing.s16),
                    HInlineNote(
                      lead: l10n.servicePreparationLead,
                      text: service.preparation!,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: HActionBar(
        children: [
          Expanded(
            child: HButton.primary(
              label: !choice.isComplete
                  ? l10n.serviceAddDisabled
                  : state.alreadyChosen
                  ? l10n.serviceUpdateBooking(price)
                  : l10n.serviceAddToBooking(price),
              onPressed: choice.isComplete ? () => _add(choice) : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// The photo of the service, with the back button over it and the rounded
/// start of the sheet below.
class _Cover extends StatelessWidget {
  const _Cover({
    required this.service,
    required this.backLabel,
    required this.onBack,
  });

  final Service service;
  final String backLabel;
  final VoidCallback onBack;

  static const double _height = 216;
  static const double _sheetOverlap = 20;

  @override
  Widget build(BuildContext context) {
    final colors = HoreliaColors.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return SizedBox(
      height: _height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(
            image: imageFromRef(service.coverRef ?? service.imageRef),
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.4),
            semanticLabel: service.coverDescription,
            excludeFromSemantics: service.coverDescription == null,
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 110,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.ink.withValues(alpha: 0.42),
                    colors.ink.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _sheetOverlap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.offWhite,
                borderRadius: HoreliaRadii.sheetRadius,
              ),
            ),
          ),
          PositionedDirectional(
            start: HoreliaSpacing.s8,
            top: top + (HoreliaSizes.topBar - HoreliaSizes.touchTarget) / 2,
            child: HPhotoButton(
              icon: HoreliaIcons.back,
              label: backLabel,
              onPressed: onBack,
            ),
          ),
        ],
      ),
    );
  }
}
