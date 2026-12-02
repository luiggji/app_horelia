import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/di/injector.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/router/app_router.dart';
import 'package:horelia_cliente/app/widgets/failure_view.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/appointments/domain/entities/appointment_summary.dart';
import 'package:horelia_cliente/features/appointments/ui/widgets/appointment_pieces.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/place_summary_card.dart';
import 'package:horelia_cliente/features/favorites/ui/widgets/favorite_tap_outcome.dart';
import 'package:horelia_cliente/features/home/domain/entities/home_feed.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_state.dart';
import 'package:horelia_cliente/features/home/ui/view_models/home_view_model.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Início (CLI-10 with an account, CLI-11 for a guest).
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) {
      final viewModel = getIt<HomeViewModel>();
      unawaited(viewModel.load());
      return viewModel;
    },
    child: HomeContent(clock: getIt<Clock>()),
  );
}

class HomeContent extends StatefulWidget {
  const HomeContent({
    required this.clock,
    this.initialScrollOffset = 0,
    super.key,
  });

  /// "Now", for the relative days (hoje, amanhã).
  final Clock clock;

  /// Where the list starts; the page goldens show the screen scrolled.
  final double initialScrollOffset;

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  late final ScrollController _scroll = ScrollController(
    initialScrollOffset: widget.initialScrollOffset,
  )..addListener(_onScroll);
  late bool _scrolled = widget.initialScrollOffset > 0;

  void _onScroll() {
    final scrolled = _scroll.offset > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(String placeId) async {
    final viewModel = context.read<HomeViewModel>();
    final outcome = await viewModel.tapFavorite(placeId);
    if (!mounted) return;
    await showFavoriteTapOutcome(
      context,
      outcome,
      resume: viewModel.resumeFavorite,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<HomeViewModel, HomeState>(
      builder: (context, state) {
        final feed = switch (state) {
          HomeSuccess(:final feed) || HomeEmpty(:final feed) => feed,
          _ => null,
        };
        return HGlowBackground(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              HBrandBar(
                brandLabel: l10n.appTitle,
                divider: _scrolled,
                actions: _actions(context, l10n, feed),
              ),
              Expanded(
                child: switch (state) {
                  HomeInitial() ||
                  HomeLoading() => _HomeSkeleton(label: l10n.loading),
                  HomeFailure(:final failure) => _failure(
                    context,
                    l10n,
                    failure,
                  ),
                  HomeSuccess(:final feed) ||
                  HomeEmpty(:final feed) => _feed(context, l10n, feed),
                },
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _actions(
    BuildContext context,
    AppLocalizations l10n,
    HomeFeed? feed,
  ) {
    if (feed == null) return const [];
    if (feed.isGuest) {
      return [
        Padding(
          padding: const EdgeInsetsDirectional.only(end: HoreliaSpacing.s8),
          child: HLink(
            label: l10n.signInShort,
            onPressed: () => unawaited(const SignInRoute().push<void>(context)),
          ),
        ),
      ];
    }
    final avatar = feed.avatarRef;
    return [
      HIconButton(
        icon: HoreliaIcons.notification,
        label: feed.unreadNotifications > 0
            ? l10n.notificationsUnread(feed.unreadNotifications)
            : l10n.notificationsLabel,
        badge: feed.unreadNotifications > 0,
        onPressed: () =>
            unawaited(const NotificationsRoute().push<void>(context)),
      ),
      if (avatar != null)
        HAvatarButton(
          image: imageFromRef(avatar),
          label: l10n.myProfile,
          onPressed: () => const ProfileRoute().go(context),
        )
      else
        HIconButton(
          icon: HoreliaIcons.profile,
          label: l10n.myProfile,
          onPressed: () => const ProfileRoute().go(context),
        ),
    ];
  }

  Widget _failure(
    BuildContext context,
    AppLocalizations l10n,
    AppFailure failure,
  ) {
    return FailureView(
      failure: failure,
      onRetry: context.read<HomeViewModel>().load,
    );
  }

  Widget _feed(BuildContext context, AppLocalizations l10n, HomeFeed feed) {
    final colors = HoreliaColors.of(context);
    final nowUtc = widget.clock.nowUtc();
    final firstName = feed.firstName;
    final next = feed.nextAppointment;
    final reminder = feed.reminder;
    const margin = EdgeInsets.symmetric(horizontal: HoreliaSpacing.listMargin);
    Widget inMargin(Widget child) => Padding(padding: margin, child: child);
    // "Agendar de novo" grows with the font, so the name of the service
    // keeps whole words, up to the width of the screen.
    final bookAgainWidth = math.max(
      _bookAgainWidth,
      math.min(
        MediaQuery.textScalerOf(context).scale(_bookAgainWidth),
        MediaQuery.sizeOf(context).width - margin.horizontal,
      ),
    );
    void discover({String? query, bool map = false}) =>
        DiscoverRoute(q: query, map: map).go(context);

    return ListView(
      controller: _scroll,
      padding: const EdgeInsets.only(
        top: HoreliaSpacing.s4,
        bottom: HoreliaSpacing.s24,
      ),
      children: [
        inMargin(
          Semantics(
            header: true,
            child: Text(
              firstName == null
                  ? l10n.homeGreetingGuest
                  : l10n.homeGreeting(firstName),
              style: HoreliaTextStyles.titleLg.copyWith(color: colors.plum),
            ),
          ),
        ),
        if (firstName != null)
          Padding(
            padding: margin.copyWith(top: 2),
            child: Text(
              l10n.homeSubtitle,
              style: HoreliaTextStyles.bodyLg.copyWith(color: colors.muted),
            ),
          ),
        const SizedBox(height: HoreliaSpacing.s16),
        inMargin(
          HSearchField.button(
            hintText: l10n.searchHint,
            onPressed: () => unawaited(const SearchRoute().push<void>(context)),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s24),
        Semantics(
          container: true,
          label: l10n.nichesLabel,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: margin,
            // Room for the shadow of the photos.
            clipBehavior: Clip.none,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: HoreliaSpacing.s14,
              children: [
                for (final niche in feed.niches)
                  HNicheItem(
                    image: imageFromRef(niche.imageRef),
                    label: niche.name,
                    onPressed: () => discover(query: niche.name),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: HoreliaSpacing.s24),
        if (feed.isGuest)
          inMargin(
            HCallout(
              title: l10n.homeGuestTitle,
              message: l10n.homeGuestMessage,
              action: HButton.primary(
                label: l10n.signInShort,
                size: HButtonSize.compact,
                expand: false,
                onPressed: () =>
                    unawaited(const SignInRoute().push<void>(context)),
              ),
            ),
          )
        else
          inMargin(
            HHeroBanner(
              image: const AssetImage(_bannerPhoto),
              title: l10n.homeBannerTitle,
              actionLabel: l10n.homeBannerAction,
              onPressed: discover,
            ),
          ),
        // A title with a link is 48 high (the link's touch area), so it
        // needs less room around it than one without.
        if (next != null) ...[
          const SizedBox(height: HoreliaSpacing.s12),
          inMargin(
            HSectionHeader(
              title: l10n.homeNextAppointment,
              actionLabel: l10n.seeAll,
              onAction: () => const AppointmentsRoute().go(context),
            ),
          ),
          inMargin(_appointment(context, l10n, next, nowUtc)),
        ],
        if (feed.bookAgain.isNotEmpty) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          inMargin(HSectionHeader(title: l10n.appointmentBookAgain)),
          const SizedBox(height: HoreliaSpacing.s10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: margin,
            clipBehavior: Clip.none,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: HoreliaSpacing.s12,
                children: [
                  for (final again in feed.bookAgain)
                    SizedBox(
                      width: bookAgainWidth,
                      child: HThumbCard(
                        small: true,
                        image: imageFromRef(again.imageRef),
                        title: again.serviceName,
                        caption: again.placeName,
                        trailing: Semantics(
                          label: l10n.repeatLabel(
                            again.serviceName,
                            again.placeName,
                          ),
                          excludeSemantics: true,
                          button: true,
                          child: HButton.outline(
                            label: l10n.repeat,
                            size: HButtonSize.compact,
                            expand: false,
                            onPressed: () => unawaited(
                              PlaceRoute(slug: again.placeSlug)
                                  .push<void>(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        if (reminder != null) ...[
          const SizedBox(height: HoreliaSpacing.s24),
          inMargin(
            HCallout(
              icon: HoreliaIcons.time,
              title: reminder.title,
              message: reminder.message,
              linkLabel: l10n.homeReminderAction,
              onPressed: () => unawaited(
                PlaceRoute(slug: reminder.placeSlug).push<void>(context),
              ),
            ),
          ),
        ],
        const SizedBox(height: HoreliaSpacing.s12),
        inMargin(
          HSectionHeader(
            title: l10n.homeNearby,
            actionLabel: feed.nearby.isEmpty ? null : l10n.seeOnMap,
            onAction: () => discover(map: true),
          ),
        ),
        if (feed.nearby.isEmpty) const SizedBox(height: HoreliaSpacing.s10),
        if (feed.nearby.isEmpty)
          inMargin(
            HNotice(
              icon: HoreliaIcons.place,
              message: '${l10n.homeNoPlacesTitle}. ${l10n.homeNoPlacesMessage}',
            ),
          ),
        for (final (index, place) in feed.nearby.indexed)
          Padding(
            padding: margin.copyWith(top: index == 0 ? 0 : HoreliaSpacing.s16),
            child: PlaceSummaryCard(
              place: place,
              nowUtc: nowUtc,
              onOpen: () =>
                  unawaited(PlaceRoute(slug: place.slug).push<void>(context)),
              onToggleFavorite: () => unawaited(_toggleFavorite(place.id)),
            ),
          ),
      ],
    );
  }

  Widget _appointment(
    BuildContext context,
    AppLocalizations l10n,
    AppointmentSummary next,
    DateTime nowUtc,
  ) {
    final professional = next.professionalName;
    return HThumbCard(
      image: imageFromRef(next.imageRef),
      title: next.serviceName,
      emphasis: formatDayTime(l10n, next.start, nowUtc),
      caption: professional == null
          ? next.placeName
          : l10n.appointmentWith(next.placeName, professional),
      footer: switch (next.status) {
        AppointmentStatus.confirmed || AppointmentStatus.attendanceConfirmed =>
          appointmentStatusTag(l10n, next.status),
        // Início only shows what is still to come.
        AppointmentStatus.completed ||
        AppointmentStatus.cancelledByClient ||
        AppointmentStatus.cancelledByEstablishment ||
        AppointmentStatus.noShow ||
        AppointmentStatus.awaitingClose => null,
      },
      onPressed: () =>
          unawaited(AppointmentRoute(id: next.id).push<void>(context)),
    );
  }

  /// The banner photo is part of the app's look, not of the feed.
  static const String _bannerPhoto = 'assets/demo/banner-rosto.jpg';

  static const double _bookAgainWidth = 300;
}

/// Início while it loads: the shape of the search, the types of service and
/// the first cards, in shimmering blocks.
class _HomeSkeleton extends StatelessWidget {
  const _HomeSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => HDelayedLoading(
    child: Semantics(
      label: label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s12,
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s24,
          ),
          children: [
            const FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: 0.5,
              child: HSkeleton(height: HoreliaSkeletonSizes.title),
            ),
            const SizedBox(height: HoreliaSpacing.s20),
            const HSkeleton(
              height: HoreliaSizes.control,
              borderRadius: HoreliaRadii.pillRadius,
            ),
            const SizedBox(height: HoreliaSpacing.s24),
            Row(
              spacing: HoreliaSpacing.s14,
              children: [
                for (var i = 0; i < 4; i++)
                  const HSkeleton(
                    width: HNicheItem.photo,
                    height: HNicheItem.photo,
                    borderRadius: HoreliaRadii.pillRadius,
                  ),
              ],
            ),
            const SizedBox(height: HoreliaSpacing.s32),
            const HPlaceCardSkeleton(),
            const SizedBox(height: HoreliaSpacing.s16),
            const HPlaceCardSkeleton(),
          ],
        ),
      ),
    ),
  );
}
