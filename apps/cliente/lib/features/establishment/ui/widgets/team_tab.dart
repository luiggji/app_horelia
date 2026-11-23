import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/professional.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_state.dart';
import 'package:horelia_cliente/features/establishment/ui/view_models/team_view_model.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The "Equipe" tab (CLI-22): who attends at the place, each with the ring
/// in the color of the salon, her next free time and a few photos of her
/// work. No stars: the rating belongs to the place.
class TeamTab extends StatelessWidget {
  const TeamTab({
    required this.place,
    required this.nowUtc,
    required this.onOpen,
    required this.onBook,
    super.key,
  });

  final Place place;
  final DateTime nowUtc;

  /// Opens the page of a professional (CLI-23).
  final ValueChanged<Professional> onOpen;

  /// Books with a professional.
  final ValueChanged<Professional> onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.read<TeamViewModel>();
    final accent = Color(place.identity.accentColor);
    return BlocBuilder<TeamViewModel, TeamState>(
      builder: (context, state) => switch (state) {
        TeamInitial() ||
        TeamLoading() => const TabSkeleton(cardHeight: 200, cards: 2),
        TeamEmpty() => TabMessage(
          icon: HoreliaIcons.profile,
          title: l10n.teamEmptyTitle,
          message: l10n.teamEmptyMessage,
        ),
        TeamFailure(:final failure) => TabMessage.failure(
          l10n,
          failure,
          onRetry: () => unawaited(viewModel.load()),
        ),
        TeamSuccess(:final team) => Padding(
          padding: const EdgeInsets.fromLTRB(
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s12,
            HoreliaSpacing.listMargin,
            HoreliaSpacing.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: HoreliaSpacing.s12,
            children: [for (final member in team) _card(l10n, member, accent)],
          ),
        ),
      },
    );
  }

  Widget _card(AppLocalizations l10n, Professional member, Color accent) {
    final slot = member.nextFreeSlot;
    final photos = member.portfolio;
    return HProfessionalCard(
      photo: member.photoRef == null ? null : imageFromRef(member.photoRef!),
      initials: member.initials,
      ringColor: accent,
      name: member.name,
      role: member.role,
      nextSlot: slot == null
          ? null
          : capitalize(formatFreeSlot(l10n, slot, nowUtc)),
      nextSlotSoon: slot != null && isToday(slot, nowUtc),
      portfolio: [
        for (final item in photos.take(3)) imageFromRef(item.imageRef),
      ],
      morePhotos: photos.length > 3 ? photos.length - 3 : 0,
      portfolioLabel: l10n.teamPortfolioLabel(member.name, photos.length),
      profileLabel: photos.isEmpty
          ? l10n.teamProfile
          : l10n.teamProfileAndPortfolio,
      onProfile: () => onOpen(member),
      actionLabel: l10n.placeBook,
      actionSemanticLabel: l10n.teamBookWith(member.name),
      onAction: () => onBook(member),
    );
  }
}
