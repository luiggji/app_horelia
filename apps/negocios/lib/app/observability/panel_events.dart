/// The events of spec 010 (contracts/app.md), ready for when PostHog is
/// turned on on the web. Names and short codes only: never an e-mail, a
/// name, a phone, a salon name nor an endpoint.
abstract final class PanelEvents {
  /// A person accepted an invitation; `role`: owner, manager, professional
  /// or reception.
  static const String invitationAccepted = 'invitation_accepted';

  /// The owner sent the salon to the review of Horélia.
  static const String onboardingSubmitted = 'onboarding_submitted';

  /// The second step was set up in this account.
  static const String secondFactorEnrolled = 'second_factor_enrolled';

  /// This browser turned the notices on; `platform`: android, ios or
  /// desktop.
  static const String webPushEnabled = 'web_push_enabled';

  /// The panel was installed on the home screen.
  static const String pwaInstalled = 'pwa_installed';

  /// "Atualizar" reloaded the panel on a new version.
  static const String newVersionReloaded = 'new_version_reloaded';
}
