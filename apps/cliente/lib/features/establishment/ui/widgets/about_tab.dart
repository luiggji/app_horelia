import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/l10n/formatters.dart';
import 'package:horelia_cliente/app/widgets/ref_image.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place.dart';
import 'package:horelia_cliente/features/establishment/ui/place_formatters.dart';
import 'package:horelia_cliente/features/establishment/ui/widgets/tab_states.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// The "Sobre" tab (CLI-25): the phrase of the salon, photos of the space,
/// opening hours, address, contact, what it offers, how it is paid and what
/// it asks of the client.
///
/// The contact is a discreet link: booking is always through the app
/// (CLAUDE.md, section 8). There is no "Ligar" and no payment here.
class AboutTab extends StatelessWidget {
  const AboutTab({
    required this.place,
    required this.nowUtc,
    required this.onDirections,
    required this.onWhatsapp,
    required this.onInstagram,
    super.key,
  });

  final Place place;
  final DateTime nowUtc;

  /// Opens the map of the phone on the way to the place; null hides "Como
  /// chegar", as for a professional who only goes to the client (FR-047).
  final VoidCallback? onDirections;

  /// Opens a conversation with the place on WhatsApp.
  final VoidCallback onWhatsapp;

  /// Opens the profile of the place on Instagram.
  final VoidCallback onInstagram;

  static const EdgeInsets _block = EdgeInsets.fromLTRB(
    HoreliaSpacing.listMargin,
    HoreliaSpacing.s20,
    HoreliaSpacing.listMargin,
    0,
  );

  IconData _amenityIcon(Amenity amenity) => switch (amenity) {
    Amenity.wifi => HoreliaIcons.wifi,
    Amenity.coffee => HoreliaIcons.coffee,
    Amenity.parking => HoreliaIcons.parking,
    Amenity.accessible => HoreliaIcons.accessible,
    Amenity.kidsArea => HoreliaIcons.kidsArea,
    Amenity.privateRoom => HoreliaIcons.privateRoom,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = Color(place.identity.accentColor);
    final gallery = place.gallery;
    final meters = formatDistanceOrNull(l10n, place.distanceMeters);
    final distance = meters == null ? null : l10n.placeDistanceAway(meters);
    Widget block(String title, Widget child) => Padding(
      padding: _block,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: HoreliaSpacing.s8,
        children: [
          BlockTitle(title: title),
          child,
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(
        top: HoreliaSpacing.s12,
        bottom: HoreliaSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Without a phrase the text of the salon stands alone.
          if (place.identity.tagline case final tagline?)
            Padding(
              padding: HoreliaSpacing.listPadding,
              child: HSalonPhrase(
                phrase: tagline,
                text: place.about.isEmpty ? null : place.about,
                accent: accent,
              ),
            )
          else if (place.about.isNotEmpty)
            Padding(
              padding: HoreliaSpacing.listPadding,
              child: Text(
                place.about,
                style: HoreliaTextStyles.body.copyWith(
                  color: HoreliaColors.of(context).ink,
                ),
              ),
            ),
          if (gallery.isNotEmpty) ...[
            const SizedBox(height: HoreliaSpacing.s16),
            Semantics(
              container: true,
              label: l10n.aboutPhotosLabel,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: HoreliaSpacing.listPadding,
                child: Row(
                  spacing: HoreliaSpacing.s10,
                  children: [
                    for (final photo in gallery)
                      ClipRRect(
                        borderRadius: HoreliaRadii.thumbRadius,
                        child: Image(
                          image: imageFromRef(photo.ref),
                          width: 132,
                          height: 100,
                          fit: BoxFit.cover,
                          semanticLabel: photo.description,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          block(l10n.aboutHours, _HoursCard(place: place, nowUtc: nowUtc)),
          block(
            l10n.aboutAddress,
            _AddressCard(
              place: place,
              distance: distance,
              onDirections: onDirections,
            ),
          ),
          if (place.whatsapp != null || place.instagram != null)
            block(
              l10n.aboutContact,
              HListGroup(
                children: [
                  if (place.whatsapp != null)
                    HSettingsRow(
                      compact: true,
                      strongTitle: true,
                      icon: HoreliaIcons.chat,
                      title: l10n.appointmentWhatsapp,
                      subtitle: l10n.aboutWhatsappHint,
                      external: true,
                      onPressed: onWhatsapp,
                    ),
                  if (place.instagram != null)
                    HSettingsRow(
                      compact: true,
                      strongTitle: true,
                      icon: HoreliaIcons.instagram,
                      title: l10n.aboutInstagramHandle(place.instagram!),
                      titleDetail: l10n.aboutInstagramSuffix,
                      external: true,
                      onPressed: onInstagram,
                    ),
                ],
              ),
            ),
          if (place.amenities.isNotEmpty)
            block(
              l10n.aboutAmenities,
              Wrap(
                spacing: HoreliaSpacing.s8,
                runSpacing: HoreliaSpacing.s8,
                children: [
                  for (final amenity in place.amenities)
                    HInfoPill(
                      icon: _amenityIcon(amenity),
                      label: l10n.amenityName(amenity.name),
                    ),
                ],
              ),
            ),
          block(
            l10n.aboutPayment,
            HListGroup(
              children: [
                HSettingsRow(
                  compact: true,
                  strongTitle: true,
                  icon: HoreliaIcons.card,
                  title: l10n.aboutPaymentTitle,
                  subtitle: place.paymentMethods.isEmpty
                      ? null
                      : l10n.aboutPaymentMethods(
                          formatList([
                            for (final method in place.paymentMethods)
                              l10n.paymentMethodName(method.name),
                          ], l10n.listAnd),
                        ),
                ),
              ],
            ),
          ),
          if (place.freeCancelHours != null ||
              place.lateToleranceMinutes != null)
            block(
              l10n.aboutPolicies,
              HListGroup(
                children: [
                  if (place.freeCancelHours != null)
                    HSettingsRow(
                      compact: true,
                      icon: HoreliaIcons.noSlots,
                      title: l10n.policyCancel(place.freeCancelHours!),
                    ),
                  if (place.lateToleranceMinutes != null)
                    HSettingsRow(
                      compact: true,
                      icon: HoreliaIcons.time,
                      title: l10n.policyLate(place.lateToleranceMinutes!),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The opening hours: today with "Aberto" or "Fechado", and the whole week
/// on demand.
class _HoursCard extends StatefulWidget {
  const _HoursCard({required this.place, required this.nowUtc});

  final Place place;
  final DateTime nowUtc;

  @override
  State<_HoursCard> createState() => _HoursCardState();
}

class _HoursCardState extends State<_HoursCard> {
  bool _allDays = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    final place = widget.place;
    final today = ZonedDateTime.fromUtc(widget.nowUtc, place.timeZone);
    final status = place.openStatus(widget.nowUtc);
    // With large text the hours and the tag go one above the other, so the
    // name of the day keeps room to be read.
    final stacked = HoreliaTextScale.isLarge(context);
    Widget day(String name, DayHours? hours, {Widget? tag}) {
      final time = tag == null || !(hours?.isClosed ?? true)
          ? Text(
              formatDayHours(l10n, hours),
              textAlign: TextAlign.end,
              style: HoreliaTextStyles.body.copyWith(
                color: hours == null || hours.isClosed
                    ? colors.muted
                    : colors.ink,
              ),
            )
          : null;
      return Container(
        constraints: const BoxConstraints(minHeight: HoreliaSizes.listRow),
        padding: const EdgeInsets.symmetric(
          horizontal: HoreliaSpacing.s16,
          vertical: HoreliaSpacing.s8,
        ),
        child: Row(
          spacing: HoreliaSpacing.s10,
          children: [
            Expanded(
              child: Text(
                name,
                style: HoreliaTextStyles.body.copyWith(
                  color: colors.ink,
                  fontWeight: tag == null ? FontWeight.w400 : FontWeight.w600,
                ),
              ),
            ),
            if (stacked)
              Flexible(
                flex: 2,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: HoreliaSpacing.s4,
                  children: [?time, ?tag],
                ),
              )
            else ...[
              ?time,
              ?tag,
            ],
          ],
        ),
      );
    }

    return HListGroup(
      children: [
        day(
          l10n.aboutToday(l10n.weekdayName('d${today.weekday}')),
          // A recess or a holiday closes the whole day.
          place.isClosedOn(today) ? null : place.hoursOn(today.weekday),
          tag: HTag(
            label: status.isOpen ? l10n.placeOpen : l10n.placeClosed,
            tone: status.isOpen ? HTagTone.success : HTagTone.neutral,
          ),
        ),
        if (_allDays)
          for (
            var weekday = DateTime.monday;
            weekday <= DateTime.sunday;
            weekday++
          )
            day(
              capitalize(l10n.weekdayName('d$weekday')),
              place.hoursOn(weekday),
            ),
        HPressable(
          onPressed: () => setState(() => _allDays = !_allDays),
          builder: (context, states) => Container(
            constraints: const BoxConstraints(
              minHeight: HoreliaSizes.touchTarget,
            ),
            color: states.contains(WidgetState.pressed) ? colors.pressed : null,
            padding: const EdgeInsets.symmetric(horizontal: HoreliaSpacing.s16),
            child: Row(
              spacing: HoreliaSpacing.s8,
              children: [
                Expanded(
                  child: Text(
                    _allDays ? l10n.aboutFewerDays : l10n.aboutAllDays,
                    style: HoreliaTextStyles.body.copyWith(
                      color: colors.raspberry,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  _allDays ? HoreliaIcons.collapse : HoreliaIcons.expand,
                  size: HoreliaSizes.iconMd,
                  color: colors.raspberry,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Where the place is: a small drawn map with its pin, the street and the
/// way to get there. A professional who only goes to the client shows her
/// neighborhood and city, never a street (FR-047).
class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.place,
    required this.distance,
    required this.onDirections,
  });

  final Place place;

  /// "a 450 m de você"; null when her location is not known.
  final String? distance;
  final VoidCallback? onDirections;

  /// Under the street: the neighborhood (or, without a street, the city)
  /// and the distance, with what is known.
  String? _secondLine(AppLocalizations l10n) {
    final address = place.address;
    final area = address.street == null ? address.city : address.neighborhood;
    final line = joinDetails([area, distance]);
    return line.isEmpty ? null : line;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = HoreliaColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: HoreliaRadii.cardRadius,
        boxShadow: HoreliaShadows.card,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            label: l10n.aboutMapLabel(place.name),
            image: true,
            child: const ExcludeSemantics(
              child: SizedBox(
                height: 104,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: HMapBlocks(
                        columns: 4,
                        rows: 3,
                        gap: 10,
                        pink: {2},
                        green: {4, 11},
                        widthFactor: 1.43,
                        heightFactor: 3.1,
                      ),
                    ),
                    HMapMarker(),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              HoreliaSpacing.s16,
              HoreliaSpacing.s8,
              HoreliaSpacing.s4,
              HoreliaSpacing.s8,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: HoreliaSpacing.s8,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: HoreliaSpacing.s4,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Without a street (FR-047) the neighborhood leads.
                      Text(
                        place.address.street ?? place.address.neighborhood,
                        style: HoreliaTextStyles.body.copyWith(
                          color: colors.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_secondLine(l10n) case final line?)
                        Text(
                          line,
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      if (place.goesToClient)
                        Text(
                          l10n.aboutGoesToClient,
                          style: HoreliaTextStyles.body.copyWith(
                            color: colors.ink,
                          ),
                        ),
                    ],
                  ),
                ),
                if (onDirections case final directions?)
                  HButton.text(
                    label: l10n.appointmentDirections,
                    trailingIcon: HoreliaIcons.external,
                    onPressed: directions,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
