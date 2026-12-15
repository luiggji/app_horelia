// The contract between the database and this app for spec 010 (T090): the
// access and the door of the panel, the invitations, the second step, the
// first steps and the terms, the registration, the team access, the summary
// and the browser notices. Each answer in supabase/tests/fixtures/rpc that
// the database generates for those functions (generate.sh) goes through the
// real repository, as Supabase would hand it over: an answer as the value, a
// refusal as the PostgrestException PostgREST raises. The test fails when a
// key the app needs is missing or an answer has a shape it does not know.
//
// The fixtures of spec 010 this app does not read, and who reads them:
// - admin_create_establishment_draft, admin_import_salon_catalog.refusal.*,
//   admin_invite_owner.refusal.*, admin_reset_second_factor and
//   get_second_factor_reset_request: the admin tool (tools/catalog_import).
// - record_second_step_attempt, second_step_locked_until and
//   use_recovery_code: the function second-step (service role); the app
//   only reads its 200 and 409 (supabase/functions/second-step).
// - claim_account_cleanups.*, claim_notification_deliveries.*: the Edge
//   Functions that deliver the notices and clean the accounts.
// - get_account_deletion_summary*, get_my_appointment*,
//   list_my_appointments*, list_my_notifications*, book_appointment,
//   cancel_appointment, reschedule_appointment, confirm_attendance and
//   set_appointment_reminder: the client app (apps/cliente/test/contract).
// - get_salon_agenda.fit_in, get_salon_agenda.unclosed,
//   get_salon_appointment.fit_in and get_salon_team*: answers of specs 008
//   and 009, regenerated with spec 010 (rpc_fixtures_008_test.dart and
//   rpc_fixtures_test.dart).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/data/repositories/establishments_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/repositories/invitations_repository_impl.dart';
import 'package:horelia_negocios/features/access/data/services/establishments_service.dart';
import 'package:horelia_negocios/features/access/data/services/invitations_service.dart';
import 'package:horelia_negocios/features/access/domain/entities/invitation.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/agenda/data/mappers/json_reader.dart';
import 'package:horelia_negocios/features/agenda/data/repositories/salon_agenda_repository_impl.dart';
import 'package:horelia_negocios/features/agenda/data/services/agenda_signals.dart';
import 'package:horelia_negocios/features/agenda/data/services/salon_agenda_service.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/repositories/supabase_terms_repository.dart';
import 'package:horelia_negocios/features/onboarding/data/services/onboarding_service.dart';
import 'package:horelia_negocios/features/onboarding/data/services/terms_service.dart';
import 'package:horelia_negocios/features/onboarding/domain/entities/onboarding.dart';
import 'package:horelia_negocios/features/registration/data/repositories/supabase_registration_repository.dart';
import 'package:horelia_negocios/features/registration/data/services/registration_service.dart';
import 'package:horelia_negocios/features/registration/domain/entities/salon_registration.dart';
import 'package:horelia_negocios/features/security/data/repositories/supabase_second_factor_repository.dart';
import 'package:horelia_negocios/features/security/data/services/second_step_service.dart';
import 'package:horelia_negocios/features/summary/data/repositories/supabase_summary_repository.dart';
import 'package:horelia_negocios/features/summary/data/services/summary_service.dart';
import 'package:horelia_negocios/features/summary/domain/entities/salon_summary.dart';
import 'package:horelia_negocios/features/team_access/data/repositories/supabase_team_access_repository.dart';
import 'package:horelia_negocios/features/team_access/data/services/team_access_service.dart';
import 'package:horelia_negocios/features/team_access/domain/entities/team_access.dart';
import 'package:horelia_negocios/features/web_notifications/data/repositories/browser_web_push_repository.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_bridge.dart';
import 'package:horelia_negocios/features/web_notifications/data/services/web_push_service.dart';
import 'package:horelia_negocios/features/web_notifications/domain/entities/web_push.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _fixtures = '../../supabase/tests/fixtures/rpc';

String _text(String name) {
  final file = File('$_fixtures/$name.json');
  expect(file.existsSync(), isTrue, reason: 'missing fixture $name.json');
  return file.readAsStringSync();
}

Object? _fixture(String name) => jsonDecode(_text(name));

void _expectKeys(Map<String, dynamic> map, List<String> keys, String where) {
  for (final key in keys) {
    expect(map.containsKey(key), isTrue, reason: '$where has no "$key"');
  }
}

/// The answer [name] as the Supabase client hands it over. A refusal is
/// thrown as PostgREST raises it: the message is the code, and the detail
/// is the text of the DETAIL of the database (JSON when it is an object or
/// a list, the bare word otherwise).
Object? _answer(String name) {
  final json = _fixture(name);
  if (!name.contains('.refusal.')) return json;
  final map = JsonReader.map(json);
  final detail = map['detail'];
  throw PostgrestException(
    message: map['message']! as String,
    code: map['code'] as String?,
    details: switch (detail) {
      null => null,
      final String text => text,
      _ => jsonEncode(detail),
    },
  );
}

/// A random id the generator writes as `true` (it is there; its value
/// changes with every reset), put back as an id, so the answer has the
/// shape the database gives.
const _id = '00000000-0000-4000-8000-000000000010';

Object? _unmasked(Object? json, String key) => switch (json) {
  final List<Object?> rows => [for (final row in rows) _unmasked(row, key)],
  final Map<String, dynamic> map when map[key] == true => {...map, key: _id},
  _ => json,
};

/// Every function of the service answers the fixture [name], passed
/// through [shape] (the identity by default).
class _Answers {
  String name = '';
  Object? Function(Object? json) shape = _same;

  static Object? _same(Object? json) => json;

  @override
  dynamic noSuchMethod(Invocation invocation) async => shape(_answer(name));
}

class _Establishments extends _Answers implements EstablishmentsService;

class _Invitations extends _Answers implements InvitationsService;

class _SecondStep extends _Answers implements SecondStepService;

class _Profiles extends _Answers implements ProfileService;

class _Onboarding extends _Answers implements OnboardingService;

class _Terms extends _Answers implements TermsService;

class _Registration extends _Answers implements RegistrationService;

class _TeamAccess extends _Answers implements TeamAccessService;

class _Summary extends _Answers implements SummaryService;

class _WebPush extends _Answers implements WebPushService;

class _Agenda extends _Answers implements SalonAgendaService;

class _Mfa extends Mock implements MfaService;

class _Auth extends Mock implements SupabaseAuthService;

class _Device extends Mock implements DeviceEntryStore;

class _Signals extends Mock implements AgendaSignals;

T _value<T>(Result<T> result) {
  expect(result, isA<Success<T>>(), reason: '$result');
  return (result as Success<T>).value;
}

AppFailure _failure<T>(Result<T> result) {
  expect(result, isA<Failure<T>>(), reason: '$result');
  return (result as Failure<T>).failure;
}

ConflictFailure _refusal<T>(Result<T> result) {
  final failure = _failure(result);
  expect(failure, isA<ConflictFailure>(), reason: '$failure');
  return failure as ConflictFailure;
}

DateTime? _instant(Object? value) =>
    value is String ? DateTime.parse(value).toUtc() : null;

void main() {
  group('the access and the door', () {
    late _Establishments answers;
    late EstablishmentsRepositoryImpl repository;

    setUp(() {
      answers = _Establishments();
      repository = EstablishmentsRepositoryImpl(answers);
    });

    const accessKeys = [
      'role',
      'active',
      'staff_member_id',
      'second_step',
      'session',
      'client',
      'min_build',
      'terms',
      'terms_version',
      'privacy_version',
      'change_summary',
      'establishment_status',
      'suspension_reason',
    ];

    test('get_my_access reads the role, the terms and the salon', () async {
      final json = JsonReader.map(_fixture('get_my_access'));
      _expectKeys(json, accessKeys, 'get_my_access');
      answers.name = 'get_my_access';
      final access = _value(await repository.getAccess('e1'));
      expect(access.role, MembershipRole.owner);
      expect(access.active, json['active']);
      expect(access.staffMemberId, json['staff_member_id']);
      expect(access.secondStep, SecondStepNeed.ok);
      expect(access.sessionEnded, isFalse);
      expect(access.clientOutdated, isFalse);
      expect(access.minBuild, json['min_build']);
      expect(access.terms, TermsNeed.accept);
      expect(access.termsVersion, json['terms_version']);
      expect(access.privacyVersion, json['privacy_version']);
      expect(access.changeSummary, [json['change_summary']]);
      expect(access.establishmentStatus, EstablishmentStatus.draft);
      expect(access.suspensionReason, isNull);
    });

    test('get_my_access.second_step_enroll asks for the second step', () async {
      _expectKeys(
        JsonReader.map(_fixture('get_my_access.second_step_enroll')),
        accessKeys,
        'get_my_access.second_step_enroll',
      );
      answers.name = 'get_my_access.second_step_enroll';
      final access = _value(await repository.getAccess('e1'));
      expect(access.secondStep, SecondStepNeed.enroll);
      expect(access.establishmentStatus, EstablishmentStatus.approved);
      expect(access.staffMemberId, isNotNull);
    });

    test('get_my_access.client_outdated asks to reload', () async {
      final json = JsonReader.map(_fixture('get_my_access.client_outdated'));
      _expectKeys(json, accessKeys, 'get_my_access.client_outdated');
      answers.name = 'get_my_access.client_outdated';
      final access = _value(await repository.getAccess('e1'));
      expect(access.clientOutdated, isTrue);
      expect(access.minBuild, json['min_build']);
      expect(access.sessionEnded, isFalse);
    });

    test('get_my_access.session_ended ends the session', () async {
      _expectKeys(
        JsonReader.map(_fixture('get_my_access.session_ended')),
        accessKeys,
        'get_my_access.session_ended',
      );
      answers.name = 'get_my_access.session_ended';
      final access = _value(await repository.getAccess('e1'));
      expect(access.sessionEnded, isTrue);
      expect(access.clientOutdated, isFalse);
    });

    test(
      'list_my_establishments reads the salon and its second step',
      () async {
        final json = JsonReader.map(_fixture('list_my_establishments'));
        final raw = JsonReader.list(json['establishments']);
        expect(raw, isNotEmpty);
        for (final item in raw) {
          _expectKeys(JsonReader.map(item), [
            'id',
            'name',
            'role',
            'status',
            'staff_member_id',
            'accent_color',
            'second_step_needed',
          ], 'establishment');
        }
        answers.name = 'list_my_establishments';
        final mine = _value(await repository.list());
        expect(mine.establishments, hasLength(raw.length));
        final first = JsonReader.map(raw.first);
        expect(mine.establishments.first.id, first['id']);
        expect(mine.establishments.first.status, EstablishmentStatus.approved);
        expect(mine.establishments.first.accentColor, isNotNull);
        expect(
          mine.establishments.first.secondStepNeeded,
          first['second_step_needed'],
        );
        expect(mine.invitations, isEmpty);
      },
    );

    test('list_my_establishments.invitation reads the invitation', () async {
      final json = JsonReader.map(
        _fixture('list_my_establishments.invitation'),
      );
      final raw = JsonReader.list(json['invitations']);
      expect(raw, hasLength(1));
      final invitation = JsonReader.map(raw.single);
      _expectKeys(invitation, [
        'id',
        'establishment_name',
        'role',
        'expires_at',
      ], 'invitation');
      answers.name = 'list_my_establishments.invitation';
      final mine = _value(await repository.list());
      expect(mine.establishments, isEmpty);
      expect(mine.invitations.single.id, invitation['id']);
      expect(
        mine.invitations.single.establishmentName,
        invitation['establishment_name'],
      );
      expect(mine.invitations.single.role, MembershipRole.owner);
      expect(
        mine.invitations.single.expiresAt,
        _instant(invitation['expires_at']),
      );
    });

    test('mark_shared_device_session gives the end of the session', () async {
      final json = JsonReader.map(_fixture('mark_shared_device_session'));
      _expectKeys(json, ['expires_at'], 'mark_shared_device_session');
      answers.name = 'mark_shared_device_session';
      final ends = _value(await repository.markSharedDevice());
      expect(ends, _instant(json['expires_at']));
      expect(ends.isUtc, isTrue);
    });

    test('accept_invitation.refusal.invitation_email_mismatch', () async {
      answers.name = 'accept_invitation.refusal.invitation_email_mismatch';
      expect(
        _refusal(await repository.acceptInvitation('i1')).code,
        'invitation_email_mismatch',
      );
    });
  });

  group('the invitation', () {
    late _Invitations answers;
    late InvitationsRepositoryImpl repository;

    setUp(() {
      answers = _Invitations();
      repository = InvitationsRepositoryImpl(answers);
    });

    test('get_invitation reads the pending invitation', () async {
      final json = JsonReader.map(_fixture('get_invitation'));
      _expectKeys(json, [
        'state',
        'establishment_name',
        'role',
        'expires_at',
        'expires_on_local',
        'invited_by_name',
        'email_masked',
      ], 'get_invitation');
      answers.name = 'get_invitation';
      final view = _value(await repository.get('i1'));
      expect(view.state, InvitationStatus.pending);
      expect(view.establishmentName, json['establishment_name']);
      expect(view.role, MembershipRole.owner);
      expect(view.expiresAt, _instant(json['expires_at']));
      expect(view.expiresOnLocal, isNotNull);
      expect(view.emailMasked, json['email_masked']);
      expect(view.invitedByName, isNull);
    });

    for (final (name, state) in [
      ('get_invitation.expired', InvitationStatus.expired),
      ('get_invitation.other_email', InvitationStatus.otherEmail),
      ('get_invitation.used', InvitationStatus.used),
    ]) {
      test('$name reads the state ${state.name}', () async {
        final json = JsonReader.map(_fixture(name));
        _expectKeys(json, ['state', 'establishment_name'], name);
        answers.name = name;
        final view = _value(await repository.get('i1'));
        expect(view.state, state);
        expect(view.establishmentName, json['establishment_name']);
        expect(view.emailMasked, json['email_masked']);
      });
    }

    test('get_invitation_by_token.refusal.not_found is not found', () async {
      answers.name = 'get_invitation_by_token.refusal.not_found';
      expect(
        _failure(await repository.getByToken('nada')),
        isA<NotFoundFailure>(),
      );
    });

    test('accept_invitation.refusal.invitation_email_mismatch', () async {
      answers.name = 'accept_invitation.refusal.invitation_email_mismatch';
      expect(
        _refusal(await repository.accept('i1')).code,
        'invitation_email_mismatch',
      );
    });

    // The generator writes only that the answer came (`t`, psql's true):
    // the id of the salon changes with every reset. Both repositories take
    // that id as the salon she joined (the fixture named below is only a
    // readable one; [_Answers.shape] puts the id in its place).
    test('accept_invitation.owner answers the salon', () async {
      expect(_text('accept_invitation.owner').trim(), 't');
      final establishments = _Establishments()
        ..name = 'mark_shared_device_session'
        ..shape = (_) => _id;
      expect(
        _value(
          await EstablishmentsRepositoryImpl(establishments)
              .acceptInvitation('i1'),
        ),
        _id,
      );
      answers
        ..name = 'mark_shared_device_session'
        ..shape = (_) => _id;
      final joined = _value(await repository.accept('i1'));
      expect((joined as JoinedEstablishment).membershipId, _id);
    });
  });

  group('the second step', () {
    test('create_recovery_codes gives the 10 codes', () async {
      final raw = JsonReader.list(_fixture('create_recovery_codes'));
      expect(raw, hasLength(10));
      final answers = _SecondStep()..name = 'create_recovery_codes';
      final repository = SupabaseSecondFactorRepository(
        mfa: _Mfa(),
        service: answers,
      );
      final codes = _value(await repository.createRecoveryCodes());
      expect(codes.codes, [for (final code in raw) '$code']);
    });

    test('sign_out_everywhere is recorded before the sign-out', () async {
      expect(_fixture('sign_out_everywhere'), '');
      final auth = _Auth();
      final device = _Device();
      when(() => auth.authStateChanges)
          .thenAnswer((_) => const Stream<AuthState>.empty());
      when(auth.signOutEverywhere).thenAnswer((_) async {});
      when(device.clearCompletedProfile).thenAnswer((_) async {});
      when(device.clearEntryChoice).thenAnswer((_) async {});
      when(device.clearPersonalData).thenAnswer((_) async {});
      final repository = SupabaseAuthRepository(
        auth: auth,
        profiles: _Profiles()..name = 'sign_out_everywhere',
        device: device,
      );
      addTearDown(repository.dispose);
      expect(await repository.signOut(everywhere: true), isA<Success<void>>());
      verify(auth.signOutEverywhere).called(1);
    });
  });

  group('the first steps and the terms', () {
    late _Onboarding answers;
    late SupabaseOnboardingRepository repository;

    setUp(() {
      answers = _Onboarding();
      repository = SupabaseOnboardingRepository(answers);
    });

    void expectFull(Map<String, dynamic> json, OnboardingState state) {
      _expectKeys(json, [
        'status',
        'required',
        'recommended',
        'has_location',
        'return_reason',
        'submitted_at',
        'approved_at',
        'listed',
      ], 'get_onboarding_state');
      final required = JsonReader.map(json['required']);
      expect(required.keys.toSet(), {
        for (final group in RequirementGroup.values) group.name,
      }, reason: 'a group of required items the app does not know');
      var items = 0;
      for (final group in required.values) {
        for (final item in JsonReader.list(group)) {
          _expectKeys(JsonReader.map(item), ['key', 'done'], 'required');
          items++;
        }
      }
      expect(state.full, isTrue);
      expect(state.required, hasLength(items));
      final recommended = JsonReader.list(json['recommended']);
      for (final item in recommended) {
        _expectKeys(JsonReader.map(item), [
          'item',
          'done',
          'skipped',
        ], 'recommended');
      }
      expect(
        state.recommended,
        hasLength(recommended.length),
        reason: 'a recommended item the app does not know',
      );
      expect(state.status, EstablishmentStatus.draft);
      expect(state.hasLocation, json['has_location']);
      expect(state.listed, json['listed']);
    }

    test('get_onboarding_state reads every item of the owner', () async {
      final json = JsonReader.map(_fixture('get_onboarding_state'));
      answers.name = 'get_onboarding_state';
      final state = _value(await repository.state('e1'));
      expectFull(json, state);
      expect(
        state.required.where((item) => item.done),
        hasLength(json['required_done']! as int),
      );
    });

    test('get_onboarding_state.professional reads only the status', () async {
      answers.name = 'get_onboarding_state.professional';
      final state = _value(await repository.state('e1'));
      expect(state.full, isFalse);
      expect(state.status, EstablishmentStatus.pendingReview);
    });

    test('skip_onboarding_item answers the first steps again', () async {
      final json = JsonReader.map(_fixture('skip_onboarding_item'));
      answers.name = 'skip_onboarding_item';
      expect(
        await repository.skip('e1', RecommendedItem.install),
        isA<Success<void>>(),
      );
      // The answer has the shape of get_onboarding_state, with the item
      // skipped: the screen reads it the same way.
      final after = _value(await repository.state('e1'));
      expectFull(json, after);
      expect(
        after.recommended.firstWhere(
          (item) => item.item == RecommendedItem.install,
        ),
        const Recommendation(item: RecommendedItem.install, skipped: true),
      );
    });

    test('submit_establishment_for_review.refusal.establishment_incomplete '
        'keeps the keys still missing', () async {
      final json = JsonReader.map(
        _fixture(
          'submit_establishment_for_review.refusal.establishment_incomplete',
        ),
      );
      answers.name =
          'submit_establishment_for_review.refusal.establishment_incomplete';
      final refusal = _refusal(await repository.submit('e1'));
      expect(refusal.code, 'establishment_incomplete');
      expect(refusal.detail, json['detail']);
    });

    test('accept_establishment_terms is a success', () async {
      _expectKeys(JsonReader.map(_fixture('accept_establishment_terms')), [
        'terms',
        'terms_version',
        'privacy_version',
      ], 'accept_establishment_terms');
      final terms = SupabaseTermsRepository(
        _Terms()..name = 'accept_establishment_terms',
      );
      expect(
        await terms.acceptEstablishmentTerms(
          establishmentId: 'e1',
          termsVersion: 'v',
          privacyVersion: 'p',
        ),
        isA<Success<void>>(),
      );
    });

    test('accept_establishment_terms.refusal.terms_version_outdated', () async {
      final terms = SupabaseTermsRepository(
        _Terms()
          ..name = 'accept_establishment_terms.refusal.terms_version_outdated',
      );
      expect(
        _refusal(
          await terms.acceptEstablishmentTerms(
            establishmentId: 'e1',
            termsVersion: '2020-01',
            privacyVersion: '2020-01',
          ),
        ).code,
        'terms_version_outdated',
      );
    });
  });

  group('the registration', () {
    late _Registration answers;
    late SupabaseRegistrationRepository repository;

    setUp(() {
      answers = _Registration();
      repository = SupabaseRegistrationRepository(answers);
    });

    const draft = RegistrationDraft(
      name: 'Studio Bela Flor',
      kind: EstablishmentKind.studio,
      document: '11222333000181',
      whatsapp: '43900000011',
      contactEmail: 'contato.belaflor@example.com',
      timezone: 'America/Sao_Paulo',
      slug: 'teste-studio-bela-flor',
      address: SalonAddress(city: 'Santo Antônio da Platina'),
    );

    void expectOwner(Map<String, dynamic> json, SalonRegistration read) {
      _expectKeys(json, [
        'name',
        'kind',
        'slug',
        'timezone',
        'whatsapp_e164',
        'postal_code',
        'street',
        'street_number',
        'address_complement',
        'district',
        'city',
        'state',
        'latitude',
        'longitude',
        'listed',
        'status',
        'document_number',
        'contact_email',
      ], 'registration');
      expect(read.canEdit, isTrue);
      expect(read.name, json['name']);
      expect(read.kind, EstablishmentKind.studio);
      expect(read.slug, json['slug']);
      expect(read.timezone, json['timezone']);
      expect(read.whatsapp, json['whatsapp_e164']);
      expect(read.address.street, json['street']);
      expect(read.address.number, json['street_number']);
      expect(read.address.complement, json['address_complement']);
      expect(read.address.postalCode, json['postal_code']);
      expect(read.address.city, json['city']);
      expect(read.hasLocation, isTrue);
      expect(read.listed, json['listed']);
      expect(read.approved, isTrue);
      expect(read.private?.document, json['document_number']);
      expect(read.private?.contactEmail, json['contact_email']);
    }

    test(
      'get_establishment_registration reads everything of the owner',
      () async {
        final json = JsonReader.map(_fixture('get_establishment_registration'));
        answers.name = 'get_establishment_registration';
        expectOwner(json, _value(await repository.get('e1')));
      },
    );

    test(
      'get_establishment_registration.manager reads the public part',
      () async {
        final json = JsonReader.map(
          _fixture('get_establishment_registration.manager'),
        );
        _expectKeys(json, [
          'name',
          'whatsapp_e164',
          'street',
          'street_number',
          'district',
          'city',
          'state',
        ], 'registration.manager');
        expect(json.containsKey('document_number'), isFalse);
        answers.name = 'get_establishment_registration.manager';
        final read = _value(await repository.get('e1'));
        expect(read.canEdit, isFalse);
        expect(read.private, isNull);
        expect(read.name, json['name']);
        expect(read.whatsapp, json['whatsapp_e164']);
        expect(read.address.street, json['street']);
      },
    );

    test('save_establishment_registration answers the registration', () async {
      final json = JsonReader.map(_fixture('save_establishment_registration'));
      answers.name = 'save_establishment_registration';
      expectOwner(
        json,
        _value(await repository.save('e1', draft, requestId: 'r1')),
      );
    });

    test('save_establishment_registration.refusal.slug_unavailable', () async {
      answers.name = 'save_establishment_registration.refusal.slug_unavailable';
      expect(
        _refusal(await repository.save('e1', draft, requestId: 'r1')).code,
        'slug_unavailable',
      );
    });

    test('set_establishment_listed is a success', () async {
      _expectKeys(JsonReader.map(_fixture('set_establishment_listed')), [
        'listed',
        'establishment_id',
      ], 'set_establishment_listed');
      answers.name = 'set_establishment_listed';
      expect(
        await repository.setListed('e1', listed: true),
        isA<Success<void>>(),
      );
    });

    test(
      'set_establishment_listed.refusal.establishment_not_approved',
      () async {
        answers.name =
            'set_establishment_listed.refusal.establishment_not_approved';
        expect(
          _refusal(await repository.setListed('e1', listed: true)).code,
          ConflictCodes.establishmentNotApproved,
        );
      },
    );
  });

  group('the team access', () {
    late _TeamAccess answers;
    late SupabaseTeamAccessRepository repository;

    setUp(() {
      answers = _TeamAccess();
      repository = SupabaseTeamAccessRepository(answers);
    });

    test('list_team_access reads every person and invitation', () async {
      final raw = JsonReader.list(_fixture('list_team_access'));
      expect(raw, isNotEmpty);
      for (final item in raw) {
        final map = JsonReader.map(item);
        _expectKeys(map, [
          'staff_member_id',
          'display_name',
          'membership_id',
          'role',
          'access',
          'invitation',
        ], 'list_team_access');
        if (map['invitation'] case final Map<String, dynamic> invitation) {
          _expectKeys(invitation, [
            'id',
            'expires_at',
            'email_masked',
            'email_failed',
          ], 'list_team_access.invitation');
        }
      }
      answers.name = 'list_team_access';
      final entries = _value(await repository.list('e1'));
      expect(
        entries,
        hasLength(raw.length),
        reason: 'an entry the app does not know',
      );
      for (final (index, item) in raw.indexed) {
        final map = JsonReader.map(item);
        final entry = entries[index];
        expect(entry.membershipId, map['membership_id']);
        expect(entry.staffMemberId, map['staff_member_id']);
        expect(entry.role, isNotNull);
        if (map['invitation'] case final Map<String, dynamic> invitation) {
          expect(entry.access, TeamAccessStatus.invited);
          expect(entry.displayName, invitation['email_masked']);
          expect(entry.invitation?.id, invitation['id']);
          expect(
            entry.invitation?.expiresAt,
            _instant(invitation['expires_at']),
          );
        } else {
          expect(entry.access, TeamAccessStatus.active);
          expect(entry.displayName, map['display_name']);
          expect(entry.invitation, isNull);
        }
      }
    });

    test(
      'list_team_access.awaiting names who accepted the link (US-103)',
      () async {
        final raw = JsonReader.list(_fixture('list_team_access.awaiting'));
        expect(raw, hasLength(1));
        final map = JsonReader.map(raw.single);
        expect(map['access'], 'awaiting');
        final invitation = JsonReader.map(map['invitation']);
        _expectKeys(invitation, [
          'id',
          'expires_at',
          'email_masked',
          'email_failed',
          'acceptor_name',
          'acceptor_email',
        ], 'list_team_access.awaiting.invitation');
        answers.name = 'list_team_access.awaiting';
        final entry = _value(await repository.list('e1')).single;
        expect(entry.access, TeamAccessStatus.awaiting);
        expect(entry.invitation?.id, invitation['id']);
        expect(entry.invitation?.acceptorName, invitation['acceptor_name']);
        expect(entry.invitation?.acceptorEmail, invitation['acceptor_email']);
        // A link for no record (a manager) is named by who accepted it.
        expect(entry.displayName, invitation['acceptor_name']);
      },
    );

    for (final name in ['create_invitation', 'resend_invitation']) {
      test('$name gives the invitation', () async {
        final raw = JsonReader.list(_fixture(name));
        expect(raw, hasLength(1));
        final row = JsonReader.map(raw.single);
        _expectKeys(row, ['invitation_id', 'token'], name);
        expect(row['invitation_id'], isTrue, reason: 'no invitation in $name');
        answers
          ..name = name
          ..shape = (json) => _unmasked(json, 'invitation_id');
        final result = name == 'create_invitation'
            ? await repository.invite(
                'e1',
                role: MembershipRole.manager,
                email: 'recepcao.fixture@horelia.test',
              )
            : await repository.resend('i1');
        final invite = _value(result);
        expect(invite.invitationId, _id);
        expect(invite.token, row['token']);
      });
    }

    for (final code in [
      'already_invited',
      'establishment_suspended',
      'invitation_daily_limit',
    ]) {
      test('create_invitation.refusal.$code', () async {
        answers.name = 'create_invitation.refusal.$code';
        expect(
          _refusal(
            await repository.invite(
              'e1',
              role: MembershipRole.manager,
              email: 'x@horelia.test',
            ),
          ).code,
          code,
        );
      });
    }

    // Audit A3: the pace of 2 minutes per e-mail.
    test('resend_invitation.refusal.invitation_sent_recently', () async {
      answers.name = 'resend_invitation.refusal.invitation_sent_recently';
      expect(
        _refusal(await repository.resend('i1')).code,
        'invitation_sent_recently',
      );
    });
  });

  group('the summary', () {
    late _Summary answers;
    late SupabaseSummaryRepository repository;

    setUp(() {
      answers = _Summary();
      repository = SupabaseSummaryRepository(answers);
    });

    test('get_salon_summary reads the trial and the numbers', () async {
      final json = JsonReader.map(_fixture('get_salon_summary'));
      _expectKeys(json, [
        'plan',
        'trial',
        'metrics',
        'active_staff',
        'over_limit',
      ], 'get_salon_summary');
      _expectKeys(JsonReader.map(json['plan']), [
        'code',
        'name',
        'max_active_staff',
      ], 'get_salon_summary.plan');
      final trial = JsonReader.map(json['trial']);
      _expectKeys(trial, [
        'ends_on',
        'days_left',
        'ending_soon',
        'ended',
        'activated',
      ], 'get_salon_summary.trial');
      final metrics = JsonReader.map(json['metrics']);
      _expectKeys(metrics, [
        'booked',
        'completed',
        'no_show',
        'cancelled_by_client',
        'cancelled_late',
        'cancelled_by_establishment',
        'no_show_rate',
        'late_cancel_rate',
      ], 'get_salon_summary.metrics');
      answers.name = 'get_salon_summary';
      final summary = _value(
        await repository.get('e1', const SummaryMonth(2026, 12)),
      );
      // In the trial, the plan does not count yet.
      expect(trial['activated'], isFalse);
      expect(summary.plan, isNull);
      expect(summary.trial?.daysLeft, trial['days_left']);
      expect(summary.trial?.endingSoon, trial['ending_soon']);
      expect(summary.trial?.ended, trial['ended']);
      expect(summary.activeStaff, json['active_staff']);
      expect(summary.overLimit, json['over_limit']);
      expect(summary.numbers.booked, metrics['booked']);
      expect(summary.numbers.completed, metrics['completed']);
      expect(summary.numbers.noShow, metrics['no_show']);
      expect(summary.numbers.cancelledByClient, metrics['cancelled_by_client']);
      expect(summary.numbers.cancelledLate, metrics['cancelled_late']);
      expect(
        summary.numbers.cancelledBySalon,
        metrics['cancelled_by_establishment'],
      );
      expect(summary.numbers.noShowRate, metrics['no_show_rate']);
      expect(summary.numbers.lateCancelRate, metrics['late_cancel_rate']);
    });

    test('get_salon_summary.refusal.invalid_month', () async {
      answers.name = 'get_salon_summary.refusal.invalid_month';
      expect(
        _refusal(await repository.get('e1', const SummaryMonth(2026, 13))).code,
        'invalid_month',
      );
    });
  });

  group('the browser notices', () {
    test('register_web_push_subscription turns the notices on', () async {
      final json = JsonReader.map(_fixture('register_web_push_subscription'));
      _expectKeys(json, ['id'], 'register_web_push_subscription');
      final repository = BrowserWebPushRepository(
        bridge: FakeWebPushBridge(),
        service: _WebPush()..name = 'register_web_push_subscription',
        vapidPublicKey: 'key',
      );
      expect(_value(await repository.enable()), WebPushStatus.on);
    });
  });

  group('the door of every salon function', () {
    for (final code in [
      ConflictCodes.clientOutdated,
      ConflictCodes.secondStepRequired,
      ConflictCodes.sessionEnded,
    ]) {
      test('get_salon_agenda.refusal.$code', () async {
        final repository = SalonAgendaRepositoryImpl(
          service: _Agenda()..name = 'get_salon_agenda.refusal.$code',
          signals: _Signals(),
        );
        final result = await repository.agenda(
          establishmentId: 'e1',
          from: const SalonDate(2026, 12, 8),
          view: AgendaView.day,
        );
        expect(_refusal(result).code, code);
      });
    }
  });
}
