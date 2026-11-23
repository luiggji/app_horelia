import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/permissions/domain/entities/permission_kind.dart';
import 'package:horelia_cliente/features/permissions/domain/repositories/permissions_repository.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_state.dart';
import 'package:horelia_cliente/features/permissions/ui/view_models/permission_view_model.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

class _MockPermissionsRepository extends Mock implements PermissionsRepository;

void main() {
  late _MockPermissionsRepository permissions;

  setUpAll(() => registerFallbackValue(PermissionKind.location));
  setUp(() {
    permissions = _MockPermissionsRepository();
    when(() => permissions.decline(any()))
        .thenAnswer((_) async => const Success(null));
  });

  PermissionViewModel build() =>
      PermissionViewModel(permissions, kind: PermissionKind.location);

  test('starts explaining the permission', () {
    final viewModel = build();
    expect(viewModel.state, const PermissionState.initial());
    expect(viewModel.kind, PermissionKind.location);
  });

  for (final answer in <Result<bool>>[
    const Success(true),
    const Success(false),
    const Failure(NetworkFailure()),
  ]) {
    blocTest<PermissionViewModel, PermissionState>(
      'asks the phone and goes on whatever the answer ($answer)',
      setUp: () =>
          when(() => permissions.request(PermissionKind.location))
              .thenAnswer((_) async => answer),
      build: build,
      act: (viewModel) => viewModel.allow(),
      expect: () => const [
        PermissionState.loading(),
        PermissionState.success(),
      ],
    );
  }

  blocTest<PermissionViewModel, PermissionState>(
    '"agora não" goes on without asking, and is not offered again',
    build: build,
    act: (viewModel) => viewModel.skip(),
    expect: () => const [PermissionState.success()],
    verify: (_) {
      verifyNever(() => permissions.request(any()));
      verify(() => permissions.decline(PermissionKind.location)).called(1);
    },
  );

  for (final (answered, offered) in <(Result<bool>, bool)>[
    (const Success(false), true),
    (const Success(true), false),
    (const Failure(NetworkFailure()), false),
  ]) {
    blocTest<PermissionViewModel, PermissionState>(
      'offers it once: ${offered ? 'never' : 'already or unknown'} answered '
      '($answered)',
      setUp: () =>
          when(() => permissions.isAnswered(PermissionKind.location))
              .thenAnswer((_) async => answered),
      build: build,
      act: (viewModel) => viewModel.offerOnce(),
      expect: () => [
        const PermissionState.checking(),
        if (offered)
          const PermissionState.initial()
        else
          const PermissionState.success(),
      ],
    );
  }
}
