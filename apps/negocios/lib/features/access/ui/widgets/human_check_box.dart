/// The box of the entry check (Turnstile, ADR-0039): the script of
/// `challenges.cloudflare.com` by `dart:js_interop` on the web; nothing off
/// it (the tests drive `HumanCheckViewModel` themselves).
library;

export 'human_check_box_stub.dart'
    if (dart.library.js_interop) 'human_check_box_web.dart';
