import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/app/demo/demo_controller.dart';
import 'package:horelia_cliente/demo/demo_data.dart';
import 'package:horelia_cliente/features/auth/data/repositories/demo_profile_repository.dart';
import 'package:horelia_cliente/features/auth/domain/entities/client_profile.dart';
import 'package:horelia_core/horelia_core.dart';

T _valueOf<T>(Result<T> result) => (result as Success<T>).value;

void main() {
  late DemoController demo;
  late DemoProfileRepository repository;
  final profile = ClientProfile(
    name: _valueOf(PersonName.parse(DemoData.fullName)),
    phone: _valueOf(BrazilianMobilePhone.parse(DemoData.phone)),
  );

  setUp(() {
    demo = DemoController(latency: Duration.zero);
    repository = DemoProfileRepository(demo);
  });

  tearDown(() => demo.dispose());

  test('has no profile before the sign-up', () async {
    expect(_valueOf(await repository.getProfile()), ClientProfileDraft.empty);
  });

  test('saves the profile and completes the sign-in', () async {
    expect(_valueOf(await repository.saveProfile(profile)), same(profile));
    expect(
      _valueOf(await repository.getProfile()),
      ClientProfileDraft(
        name: profile.name.value,
        phone: profile.phone.formatted,
      ),
    );
    expect(demo.session.value, DemoSession.signedIn);
  });

  test('forgets everything when the demonstration restarts', () async {
    await repository.saveProfile(profile);
    demo.reset();
    expect(_valueOf(await repository.getProfile()), ClientProfileDraft.empty);
  });

  test('fails as the scenario says, without saving', () async {
    demo.scenario.value = DemoScenario.error;
    expect(
      await repository.saveProfile(profile),
      const Failure<ClientProfile>(ServerFailure()),
    );
    expect(demo.session.value, DemoSession.none);
  });
}
