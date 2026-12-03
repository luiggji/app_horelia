import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/identity/domain/entities/photo_upload.dart';
import 'package:horelia_negocios/features/identity/domain/entities/salon_identity.dart';
import 'package:horelia_negocios/features/identity/domain/repositories/salon_identity_repository.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_state.dart';
import 'package:horelia_negocios/features/identity/ui/view_models/identity_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/recording_analytics.dart';
import '../identity_fixtures.dart';

class _MockRepository extends Mock implements SalonIdentityRepository;

void main() {
  late _MockRepository repository;
  late RecordingAnalytics analytics;

  setUpAll(() => registerFallbackValue(const IdentityDraft()));

  setUp(() {
    repository = _MockRepository();
    analytics = RecordingAnalytics();
  });

  IdentityViewModel build() =>
      IdentityViewModel(repository, analytics, establishmentId: 'e');

  final form = IdentityForm.of(identity());

  group('open', () {
    blocTest<IdentityViewModel, IdentityState>(
      'loading, then the identity as saved',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => Success(identity())),
      build: build,
      act: (vm) => vm.open(),
      expect: () => [
        const IdentityState.loading(),
        IdentityState.editing(form),
      ],
      verify: (vm) {
        expect(vm.dirty, isFalse);
        expect(vm.busy, isFalse);
        expect(vm.form?.canEdit, isTrue);
      },
    );

    blocTest<IdentityViewModel, IdentityState>(
      'offline is a failure; retry reads again',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      act: (vm) => vm.retry(),
      expect: () => [
        const IdentityState.loading(),
        const IdentityState.failure(NetworkFailure()),
      ],
      verify: (vm) => expect(vm.form, isNull),
    );
  });

  group('editing', () {
    blocTest<IdentityViewModel, IdentityState>(
      'the texts, the comforts and the payments; discard goes back',
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) => vm
        ..setTagline('Nova')
        ..setInitials('ab')
        ..setDescription('Desc')
        ..setInstagram('@x')
        ..toggleAmenity(Amenity.coffee)
        ..toggleAmenity(Amenity.wifi)
        ..togglePayment(PaymentMethod.cash)
        ..togglePayment(PaymentMethod.pix)
        ..discard(),
      skip: 8,
      expect: () => [IdentityState.editing(form)],
      verify: (vm) => expect(vm.dirty, isFalse),
    );

    blocTest<IdentityViewModel, IdentityState>(
      'only to consult: nothing changes',
      build: build,
      seed: () =>
          IdentityState.editing(IdentityForm.of(identity(canEdit: false))),
      act: (vm) async {
        vm.setTagline('x');
        await vm.chooseColor('#000000');
        await vm.save();
      },
      expect: () => <IdentityState>[],
    );

    blocTest<IdentityViewModel, IdentityState>(
      'nothing before it opens',
      build: build,
      act: (vm) async {
        vm.discard();
        await vm.photoSent();
        await vm.useSuggestedColor();
        await vm.save();
      },
      expect: () => <IdentityState>[],
    );
  });

  group('color', () {
    const light = ColorSuggestion(
      chosen: '#F2B8C6',
      valid: false,
      suggested: '#A8566F',
    );

    blocTest<IdentityViewModel, IdentityState>(
      'a light color: the database suggests a darker tone, "Usar este tom"',
      setUp: () {
        when(() => repository.suggestColor('#F2B8C6'))
            .thenAnswer((_) async => const Success(light));
        when(() => repository.suggestColor('#A8566F')).thenAnswer(
          (_) async =>
              const Success(ColorSuggestion(chosen: '#A8566F', valid: true)),
        );
      },
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) async {
        await vm.chooseColor('#f2b8c6');
        expect(vm.form?.colorUnreadable, isTrue);
        await vm.chooseColor('#F2B8C6');
        await vm.useSuggestedColor();
      },
      verify: (vm) {
        expect(vm.form?.draft.accentColor, '#A8566F');
        expect(vm.form?.colorUnreadable, isFalse);
        expect(vm.form?.color?.valid, isTrue);
      },
    );

    blocTest<IdentityViewModel, IdentityState>(
      'the answer of a color chosen before does not count',
      setUp: () {
        final slow = Completer<Result<ColorSuggestion>>();
        when(() => repository.suggestColor('#111111'))
            .thenAnswer((_) => slow.future);
        when(() => repository.suggestColor('#222222')).thenAnswer(
          (_) async =>
              const Success(ColorSuggestion(chosen: '#222222', valid: true)),
        );
        addTearDown(
          () => slow.complete(
            const Success(ColorSuggestion(chosen: '#111111', valid: false)),
          ),
        );
      },
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) async {
        unawaited(vm.chooseColor('#111111'));
        await vm.chooseColor('#222222');
      },
      verify: (vm) => expect(vm.form?.color?.chosen, '#222222'),
    );

    blocTest<IdentityViewModel, IdentityState>(
      'a color out of the format points at the color; offline says why',
      setUp: () {
        when(() => repository.suggestColor('#ZZZZZZ')).thenAnswer(
          (_) async => const Failure(
            ConflictFailure(code: PhotoCodes.invalidAccentColor),
          ),
        );
        when(() => repository.suggestColor('#000000'))
            .thenAnswer((_) async => const Failure(NetworkFailure()));
      },
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) async {
        await vm.chooseColor('#zzzzzz');
        expect(
          (vm.state as IdentityEditing).errors[IdentityField.color],
          PhotoCodes.invalidAccentColor,
        );
        await vm.chooseColor('#000000');
      },
      verify: (vm) =>
          expect((vm.state as IdentityEditing).failure, isA<NetworkFailure>()),
    );

    blocTest<IdentityViewModel, IdentityState>(
      'the same color again asks nothing',
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) => vm.chooseColor('#b63b64'),
      expect: () => <IdentityState>[],
    );
  });

  group('saving', () {
    final changed = form.copyWith(
      draft: form.draft.copyWith(tagline: 'Frase nova'),
    );

    blocTest<IdentityViewModel, IdentityState>(
      'locked, sent once, then saved with the event',
      setUp: () =>
          when(() => repository.save('e', any()))
              .thenAnswer((_) async => const Success(null)),
      build: build,
      seed: () => IdentityState.editing(changed),
      act: (vm) async {
        final first = vm.save();
        expect(vm.busy, isTrue);
        await vm.save();
        await first;
      },
      expect: () => [
        IdentityState.saving(changed),
        IdentityState.editing(
          IdentityForm(
            identity: identity().copyWith(saved: changed.draft),
            draft: changed.draft,
          ),
          saved: true,
        ),
      ],
      verify: (_) {
        verify(() => repository.save('e', changed.draft)).called(1);
        expect(analytics.names, ['identity_saved']);
      },
    );

    blocTest<IdentityViewModel, IdentityState>(
      'without changes nothing is sent',
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) => vm.save(),
      expect: () => <IdentityState>[],
    );

    blocTest<IdentityViewModel, IdentityState>(
      'a phrase of 81 or a color without reading: told, nothing sent',
      build: build,
      seed: () => IdentityState.editing(
        form.copyWith(
          draft: form.draft.copyWith(tagline: 'a' * 81, accentColor: '#F2B8C6'),
          color: const ColorSuggestion(chosen: '#F2B8C6', valid: false),
        ),
      ),
      act: (vm) => vm.save(),
      verify: (vm) {
        expect((vm.state as IdentityEditing).errors.keys.toSet(), {
          IdentityField.tagline,
          IdentityField.color,
        });
        verifyNever(() => repository.save(any(), any()));
      },
    );

    for (final (failure, field) in <(AppFailure, IdentityField?)>[
      (
        const ConflictFailure(code: 'vetoed_term', detail: 'tagline'),
        IdentityField.tagline,
      ),
      (
        const ConflictFailure(code: 'vetoed_term', detail: 'description'),
        IdentityField.description,
      ),
      (
        const ConflictFailure(code: PhotoCodes.invalidInstagram),
        IdentityField.instagram,
      ),
      (
        const ConflictFailure(code: PhotoCodes.invalidInitials),
        IdentityField.initials,
      ),
      (
        const ConflictFailure(code: PhotoCodes.invalidTagline),
        IdentityField.tagline,
      ),
      (
        const ConflictFailure(code: PhotoCodes.invalidDescription),
        IdentityField.description,
      ),
      (
        const ConflictFailure(code: PhotoCodes.invalidAccentColor),
        IdentityField.color,
      ),
      (const ConflictFailure(code: 'vetoed_term', detail: 'name'), null),
      (const NetworkFailure(), null),
      (const PermissionFailure(), null),
    ]) {
      blocTest<IdentityViewModel, IdentityState>(
        '$failure points at $field and keeps what she typed',
        setUp: () =>
            when(() => repository.save('e', any()))
                .thenAnswer((_) async => Failure(failure)),
        build: build,
        seed: () => IdentityState.editing(changed),
        act: (vm) => vm.save(),
        skip: 1,
        expect: () => [
          IdentityState.editing(
            changed,
            errors: {?field: failure is ConflictFailure ? failure.code! : ''},
            failure: field == null ? failure : null,
          ),
        ],
      );
    }
  });

  group('a logo or a cover sent', () {
    blocTest<IdentityViewModel, IdentityState>(
      'reads the identity again and keeps what she typed',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => Success(identity(logo: photo('l')))),
      build: build,
      seed: () => IdentityState.editing(
        form.copyWith(draft: form.draft.copyWith(tagline: 'Digitada')),
      ),
      act: (vm) => vm.photoSent(),
      verify: (vm) {
        expect(vm.form?.identity.logo?.id, 'l');
        expect(vm.form?.draft.tagline, 'Digitada');
      },
    );

    blocTest<IdentityViewModel, IdentityState>(
      'reading again offline says why',
      setUp: () =>
          when(() => repository.load('e'))
              .thenAnswer((_) async => const Failure(NetworkFailure())),
      build: build,
      seed: () => IdentityState.editing(form),
      act: (vm) => vm.photoSent(),
      expect: () => [
        IdentityState.editing(form, failure: const NetworkFailure()),
      ],
    );
  });
}
