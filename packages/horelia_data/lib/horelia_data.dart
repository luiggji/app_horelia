/// Supabase access shared by the Horélia apps: configuration per environment,
/// bootstrap, the session in secure storage and the translation of every
/// Supabase error into an `AppFailure`.
///
/// Only the `data` layer of a feature imports this package (CLAUDE.md,
/// section 6).
library;

export 'src/bootstrap/horelia_supabase.dart';
export 'src/config/supabase_config.dart';
export 'src/errors/supabase_failure_mapper.dart';
export 'src/session/secure_storage.dart';
