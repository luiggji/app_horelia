import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/auth/domain/services/entry_check.dart';
import 'package:horelia_cliente/features/auth/ui/view_models/entry_check_view_model.dart';

import '../../../../helpers/fake_entry_check.dart';

void main() {
  late FakeEntryCheck check;

  setUp(() => check = FakeEntryCheck());
  tearDown(() => check.dispose());

  test('starts where the check is', () async {
    check.moveTo(EntryCheckStage.invisible);
    final viewModel = EntryCheckViewModel(check);

    expect(viewModel.state, EntryCheckStage.invisible);
    expect(viewModel.enabled, isTrue);
    await viewModel.close();
  });

  blocTest<EntryCheckViewModel, EntryCheckStage>(
    'follows the check: out of sight, then the challenge',
    build: () => EntryCheckViewModel(check),
    act: (_) => check
      ..moveTo(EntryCheckStage.invisible)
      ..moveTo(EntryCheckStage.challenge)
      ..moveTo(EntryCheckStage.idle),
    expect: () => const [
      EntryCheckStage.invisible,
      EntryCheckStage.challenge,
      EntryCheckStage.idle,
    ],
  );

  blocTest<EntryCheckViewModel, EntryCheckStage>(
    'closing the sheet of the challenge cancels the check',
    build: () => EntryCheckViewModel(check),
    act: (viewModel) {
      check.moveTo(EntryCheckStage.challenge);
      viewModel.cancel();
    },
    skip: 1,
    expect: () => const [EntryCheckStage.idle],
    verify: (_) => expect(check.cancelled, isTrue),
  );

  blocTest<EntryCheckViewModel, EntryCheckStage>(
    'with no challenge open there is nothing to cancel',
    build: () => EntryCheckViewModel(check),
    act: (viewModel) => viewModel.cancel(),
    expect: () => const <EntryCheckStage>[],
    verify: (_) => expect(check.cancelled, isFalse),
  );
}
