import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/change_preview.dart';
import 'package:horelia_negocios/features/salon_changes/domain/entities/schedule_change.dart';
import 'package:horelia_negocios/features/salon_changes/domain/repositories/change_preview_repository.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_state.dart';
import 'package:horelia_negocios/features/salon_changes/ui/view_models/change_preview_view_model.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements ChangePreviewRepository;

const _change = ServicePauseChange('s');

AffectedAppointment _appointment(String id) => AffectedAppointment(
  appointmentId: id,
  startsAt: DateTime.utc(2026, 12, 9, 12),
  endsAt: DateTime.utc(2026, 12, 9, 13),
  clientLabel: 'Fernanda',
  staffDisplayName: 'Ana',
);

final _reached = ChangePreview(
  kind: ChangeKind.servicePause,
  appointmentsCount: 14,
  appointments: [_appointment('1'), _appointment('2')],
);

final _again = ChangePreview(
  kind: ChangeKind.servicePause,
  appointmentsCount: 15,
  appointments: [_appointment('1'), _appointment('2'), _appointment('3')],
);

const _nothing = ChangePreview(kind: ChangeKind.servicePause);

const _blocking = ChangePreview(
  kind: ChangeKind.closure,
  blocking: true,
  appointmentsCount: 2,
);

void main() {
  late _MockRepository repository;
  late int commits;
  late Result<void> Function() answer;

  setUpAll(() => registerFallbackValue(_change));

  setUp(() {
    repository = _MockRepository();
    commits = 0;
    answer = () => const Success(null);
  });

  ChangePreviewViewModel build() => ChangePreviewViewModel(
    repository,
    establishmentId: 'e',
    change: _change,
    commit: () async {
      commits++;
      return answer();
    },
  );

  void preview(Result<ChangePreview> result) =>
      when(() => repository.preview('e', any()))
          .thenAnswer((_) async => result);

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'a long list waits for "Confirmar"; "e mais 12"',
    setUp: () => preview(Success(_reached)),
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const ChangePreviewState.loading(),
      ChangePreviewState.ready(_reached),
    ],
    verify: (viewModel) {
      expect(commits, 0);
      expect(_reached.notListed, 12);
      expect(viewModel.busy, isFalse);
    },
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'reaching nothing, it is made at once, without the sheet',
    setUp: () => preview(const Success(_nothing)),
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const ChangePreviewState.loading(),
      const ChangePreviewState.confirming(_nothing),
      const ChangePreviewState.done(_nothing, direct: true),
    ],
    verify: (_) => expect(commits, 1),
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'reaching nothing, a failed change shows the sheet with the failure',
    setUp: () {
      preview(const Success(_nothing));
      answer = () => const Failure(NetworkFailure());
    },
    build: build,
    act: (viewModel) => viewModel.open(),
    expect: () => [
      const ChangePreviewState.loading(),
      const ChangePreviewState.confirming(_nothing),
      const ChangePreviewState.ready(_nothing, failure: NetworkFailure()),
    ],
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'the preview fails: offline told apart, retry reads again',
    setUp: () => preview(const Failure(NetworkFailure())),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      expect((viewModel.state as ChangePreviewFailure).offline, isTrue);
      preview(Success(_reached));
      await viewModel.retry();
    },
    expect: () => [
      const ChangePreviewState.loading(),
      const ChangePreviewState.failure(NetworkFailure()),
      const ChangePreviewState.loading(),
      ChangePreviewState.ready(_reached),
    ],
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'any other failure is not offline',
    setUp: () => preview(const Failure(ServerFailure())),
    build: build,
    act: (viewModel) => viewModel.open(),
    verify: (viewModel) =>
        expect((viewModel.state as ChangePreviewFailure).offline, isFalse),
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'a change that will be refused never confirms ("Entendi")',
    setUp: () => preview(const Success(_blocking)),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      await viewModel.confirm();
    },
    expect: () => [
      const ChangePreviewState.loading(),
      const ChangePreviewState.ready(_blocking),
    ],
    verify: (_) => expect(commits, 0),
  );

  blocTest<ChangePreviewViewModel, ChangePreviewState>(
    'a refusal already known never confirms',
    setUp: () => preview(
      const Success(
        ChangePreview(kind: ChangeKind.timeOff, refusal: 'staff_inactive'),
      ),
    ),
    build: build,
    act: (viewModel) async {
      await viewModel.open();
      await viewModel.confirm();
    },
    verify: (_) => expect(commits, 0),
  );

  group('confirm', () {
    blocTest<ChangePreviewViewModel, ChangePreviewState>(
      'locks and a double tap makes the change once',
      setUp: () => preview(Success(_reached)),
      build: build,
      seed: () => ChangePreviewState.ready(_reached),
      act: (viewModel) async {
        final first = viewModel.confirm();
        expect(viewModel.busy, isTrue);
        await viewModel.confirm();
        await first;
      },
      expect: () => [
        ChangePreviewState.confirming(_reached),
        ChangePreviewState.done(_reached),
      ],
      verify: (_) => expect(commits, 1),
    );

    blocTest<ChangePreviewViewModel, ChangePreviewState>(
      'agenda_conflict brings the new list (rule 17)',
      setUp: () {
        preview(Success(_again));
        answer = () =>
            const Failure(ConflictFailure(code: ConflictCodes.agendaConflict));
      },
      build: build,
      seed: () => ChangePreviewState.ready(_reached),
      act: (viewModel) => viewModel.confirm(),
      expect: () => [
        ChangePreviewState.confirming(_reached),
        ChangePreviewState.ready(_again, changedMeanwhile: true),
      ],
    );

    blocTest<ChangePreviewViewModel, ChangePreviewState>(
      'agenda_conflict without a new preview keeps the old with the failure',
      setUp: () {
        preview(const Failure(NetworkFailure()));
        answer = () =>
            const Failure(ConflictFailure(code: ConflictCodes.agendaConflict));
      },
      build: build,
      seed: () => ChangePreviewState.ready(_reached),
      act: (viewModel) => viewModel.confirm(),
      expect: () => [
        ChangePreviewState.confirming(_reached),
        ChangePreviewState.ready(
          _reached,
          failure: const ConflictFailure(code: ConflictCodes.agendaConflict),
        ),
      ],
    );

    blocTest<ChangePreviewViewModel, ChangePreviewState>(
      'another refusal keeps the preview, nothing changed',
      setUp: () => answer = () =>
          const Failure(ConflictFailure(code: ConflictCodes.serviceDeleted)),
      build: build,
      seed: () => ChangePreviewState.ready(_reached),
      act: (viewModel) => viewModel.confirm(),
      expect: () => [
        ChangePreviewState.confirming(_reached),
        ChangePreviewState.ready(
          _reached,
          failure: const ConflictFailure(code: ConflictCodes.serviceDeleted),
        ),
      ],
    );

    blocTest<ChangePreviewViewModel, ChangePreviewState>(
      'does nothing while loading',
      build: build,
      act: (viewModel) => viewModel.confirm(),
      expect: () => const <ChangePreviewState>[],
    );
  });

  test('closing while the preview comes drops the answer', () async {
    final completer = Completer<Result<ChangePreview>>();
    when(() => repository.preview('e', any()))
        .thenAnswer((_) => completer.future);
    final viewModel = build();
    final opening = viewModel.open();
    await viewModel.close();
    completer.complete(Success(_reached));
    await opening;
    expect(viewModel.state, const ChangePreviewState.loading());
  });
}
