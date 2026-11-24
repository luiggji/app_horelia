import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_account.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_cliente/features/auth/domain/repositories/profile_repository.dart';
import 'package:horelia_core/horelia_core.dart';

/// [ProfileRepository] of the demonstration: keeps the profile in memory and
/// completes the sign-in.
class DemoProfileRepository implements ProfileRepository {
  DemoProfileRepository(this._demo);

  final DemoController _demo;

  DemoAccount get _account => _demo.memory(DemoAccount.new);

  @override
  Future<Result<ClientProfileDraft>> getProfile() => _demo.respond(() {
    final profile = _account.profile;
    return profile == null
        ? ClientProfileDraft.empty
        : ClientProfileDraft(
            name: profile.name.value,
            phone: profile.phone.formatted,
          );
  });

  @override
  Future<Result<ClientProfile>> saveProfile(ClientProfile profile) =>
      _demo.respond(() {
        _account.profile = profile;
        _demo.session.value = DemoSession.signedIn;
        return profile;
      });
}
