/// What the client already answered to the offer of notifications (CLI-06)
/// on this phone, for one account (research R9).
enum NotificationOffer {
  /// Never offered on this phone for this account.
  never,

  /// "Agora não" at the sign-up or right after signing in: offered once
  /// more, at the first "Horário marcado".
  laterAtSignUp,

  /// "Agora não" twice: not offered again.
  laterTwice,

  /// She allowed them.
  granted,

  /// She said no when the phone asked: never offered again.
  deniedBySystem,
}

/// Where the offer of notifications may show (Q2 and P1).
enum OfferMoment {
  /// At the end of the entry flow of a new account.
  signUp,

  /// Right after signing in to an account that already exists.
  signIn,

  /// On "Horário marcado" (CLI-35).
  booked,
}

/// How she answered the offer.
enum OfferAnswer {
  /// The phone allowed them.
  granted,

  /// The phone said no.
  denied,

  /// "Agora não", without asking the phone (FR-014).
  later,
}
