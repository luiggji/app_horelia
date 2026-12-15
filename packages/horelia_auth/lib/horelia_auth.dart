/// The Horélia account shared by the apps (spec 003): the session, the
/// six-digit code by e-mail and the profile on Supabase Auth.
///
/// Moved out of `apps/cliente/lib/features/auth` by the extraction rule
/// (CLAUDE.md, section 4) when Horélia Negócios became its second user. The
/// domain is pure Dart; the data layer wraps Supabase.
library;

export 'src/data/mappers/mfa_mapper.dart';
export 'src/data/mappers/profile_row_mapper.dart';
export 'src/data/repositories/supabase_auth_repository.dart';
export 'src/data/repositories/supabase_profile_repository.dart';
export 'src/data/services/device_entry_store.dart';
export 'src/data/services/profile_service.dart';
export 'src/data/services/supabase_auth_service.dart';
export 'src/data/services/supabase_mfa_service.dart';
export 'src/domain/entities/auth_session.dart';
export 'src/domain/entities/client_profile.dart';
export 'src/domain/entities/email_code_policy.dart';
export 'src/domain/entities/mfa_factor.dart';
export 'src/domain/entities/sign_in_outcome.dart';
export 'src/domain/repositories/auth_repository.dart';
export 'src/domain/repositories/profile_repository.dart';
export 'src/domain/services/mfa_service.dart';
export 'src/domain/services/provider_sign_in.dart';
