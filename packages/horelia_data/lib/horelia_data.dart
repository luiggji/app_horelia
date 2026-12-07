/// Supabase access shared by the Horélia apps: configuration per environment,
/// bootstrap, the session in secure storage, the translation of every
/// Supabase error into an `AppFailure` and the live signals of the Realtime.
///
/// Only the `data` layer of a feature imports this package (CLAUDE.md,
/// section 6).
library;

export 'src/bootstrap/horelia_supabase.dart';
export 'src/config/supabase_config.dart';
export 'src/errors/supabase_failure_mapper.dart';
export 'src/realtime/horelia_realtime.dart';
export 'src/realtime/realtime_transport.dart';
export 'src/realtime/supabase_realtime_transport.dart';
export 'src/session/account_refusals.dart';
export 'src/session/browser_session_storage.dart';
export 'src/session/secure_storage.dart';
