/// Whether this phone may show the notifications of Horélia (spec 006,
/// contracts/app.md).
enum PushPermission {
  /// The phone shows them.
  granted,

  /// She said no on the phone, or turned them off in its settings.
  denied,

  /// Android 13 or newer, and the phone never asked her.
  notAsked,

  /// No push here: an iPhone, the web preview, a build without the keys of
  /// the push service, or the channel turned off by Horélia (FR-011,
  /// FR-018).
  unsupported,
}
