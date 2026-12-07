import 'dart:async';

/// What the panel can do about installing it (FR-039).
abstract interface class InstallBridge {
  /// Chrome or Edge offered to install it (`beforeinstallprompt`).
  bool get canPrompt;

  /// The page runs on its own screen (installed).
  bool get standalone;

  /// An iPhone or iPad, where Safari has no prompt: only the steps.
  bool get apple;

  /// Each time the offer arrives, and when the panel is installed.
  Stream<void> get changes;

  /// The panel was installed (`appinstalled`).
  Stream<void> get installed;

  /// Opens the browser's own question; true when the person accepted.
  Future<bool> prompt();
}

/// An install bridge in memory, for the tests and off the web.
class FakeInstallBridge implements InstallBridge {
  FakeInstallBridge({this.standalone = false, this.apple = false});

  // Synchronous, so a test sees the answer at once.
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );
  final StreamController<void> _installed = StreamController<void>.broadcast(
    sync: true,
  );

  bool _offer = false;

  /// The answer of the next [prompt].
  bool accepts = true;

  /// How many times the browser's question was opened.
  int prompts = 0;

  @override
  bool standalone;

  @override
  bool apple;

  @override
  bool get canPrompt => _offer;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Stream<void> get installed => _installed.stream;

  /// The browser offers to install (the fake `beforeinstallprompt`).
  void offer() {
    _offer = true;
    _changes.add(null);
  }

  /// The browser installed it (the fake `appinstalled`).
  void install() {
    _offer = false;
    standalone = true;
    _installed.add(null);
    _changes.add(null);
  }

  @override
  Future<bool> prompt() async {
    prompts++;
    _offer = false;
    return accepts;
  }
}
