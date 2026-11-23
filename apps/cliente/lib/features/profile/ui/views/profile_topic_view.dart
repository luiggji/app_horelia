import 'package:flutter/material.dart';
import 'package:horelia_cliente/app/shell/coming_soon_view.dart';
import 'package:horelia_cliente/l10n/gen/app_localizations.dart';

/// What the profile screens link to and is not built yet: help, the legal
/// pages, the device permissions, the copy of the data, the photo and the
/// invitation to Horélia Negócios. Each one gets its screen (or leaves the
/// app) with its own spec.
enum ProfileTopic {
  /// Ajuda.
  help,

  /// Termos e privacidade: the two legal pages, from the profile.
  legal,

  /// Termos de Uso.
  terms,

  /// Política de Privacidade.
  privacyPolicy,

  /// The invitation to Horélia Negócios.
  business,

  /// Baixar uma cópia dos meus dados.
  dataExport,

  /// The location permission, in the settings of the phone.
  locationPermission,

  /// The photos permission, in the settings of the phone.
  photosPermission,

  /// Trocar foto.
  changePhoto,
}

/// The placeholder of a [ProfileTopic]: its title and "em breve", so no row
/// of the profile is a dead end.
class ProfileTopicView extends StatelessWidget {
  const ProfileTopicView({required this.topic, super.key});

  final ProfileTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ComingSoonScreen(
      title: switch (topic) {
        ProfileTopic.help => l10n.profileHelp,
        ProfileTopic.legal => l10n.profileTerms,
        ProfileTopic.terms => l10n.legalTerms,
        ProfileTopic.privacyPolicy => l10n.legalPrivacy,
        ProfileTopic.business => l10n.profileBusinessName,
        ProfileTopic.dataExport => l10n.privacyExportTitle,
        ProfileTopic.locationPermission => l10n.privacyLocationTitle,
        ProfileTopic.photosPermission => l10n.privacyPhotosTitle,
        ProfileTopic.changePhoto => l10n.accountChangePhoto,
      },
    );
  }
}
