import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';

/// The demonstration account in memory: how she signed in, the e-mail that
/// got the code and the profile, shared by the auth and profile repositories.
/// Reset with the demonstration.
class DemoAccount {
  SignInMethod? lastMethod;
  String? email;
  ClientProfile? profile;
}
