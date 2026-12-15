/// The salon computer could not be marked after a right code (spec 010,
/// FR-028): she was signed out, and the sign-in says so once.
class SharedDeviceNotice {
  bool _pending = false;

  /// The mark failed twice; she is being signed out.
  void markFailed() => _pending = true;

  /// Whether the notice is still to be shown; reading it marks it shown.
  bool take() {
    final pending = _pending;
    _pending = false;
    return pending;
  }
}
