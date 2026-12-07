import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/app/access/access_gate.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/access/domain/entities/salon_access.dart';
import 'package:horelia_negocios/features/access/domain/repositories/establishments_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockEstablishments extends Mock implements EstablishmentsRepository;

const String _salon = 'salon-1';

const SalonAccess _ok = SalonAccess(
  role: MembershipRole.owner,
  establishmentStatus: EstablishmentStatus.approved,
);

SalonAccess _with({
  bool sessionEnded = false,
  bool clientOutdated = false,
  SecondStepNeed secondStep = SecondStepNeed.ok,
  TermsNeed terms = TermsNeed.ok,
}) => SalonAccess(
  role: MembershipRole.owner,
  establishmentStatus: EstablishmentStatus.approved,
  sessionEnded: sessionEnded,
  clientOutdated: clientOutdated,
  secondStep: secondStep,
  terms: terms,
);

// Spec 010, T066: the order of the gate (contracts/app.md, "Rotas") and
// every route of a salon opened by its address (rule 15).
void main() {
  final agenda = Uri.parse('/e/$_salon/agenda?date=2026-12-07');

  group('gateStop', () {
    test('follows the order of the contract', () {
      expect(gateStop(_ok), isNull);
      expect(
        gateStop(
          _with(
            sessionEnded: true,
            clientOutdated: true,
            secondStep: SecondStepNeed.enroll,
            terms: TermsNeed.accept,
          ),
        ),
        GateStop.sessionEnded,
      );
      expect(
        gateStop(
          _with(
            clientOutdated: true,
            secondStep: SecondStepNeed.verify,
            terms: TermsNeed.accept,
          ),
        ),
        GateStop.outdated,
      );
      expect(
        gateStop(
          _with(secondStep: SecondStepNeed.enroll, terms: TermsNeed.accept),
        ),
        GateStop.enrollSecondStep,
      );
      expect(
        gateStop(
          _with(secondStep: SecondStepNeed.verify, terms: TermsNeed.accept),
        ),
        GateStop.verifySecondStep,
      );
      expect(gateStop(_with(terms: TermsNeed.accept)), GateStop.terms);
    });
  });

  group('gateLocation', () {
    test('sends each stop to its screen and back by from', () {
      String? at(SalonAccess access) => gateLocation(access, _salon, agenda);
      final from = Uri.encodeQueryComponent(agenda.toString());
      expect(at(_ok), isNull);
      expect(at(_with(sessionEnded: true)), isNull);
      expect(at(_with(clientOutdated: true)), '/update?from=$from');
      expect(
        at(_with(secondStep: SecondStepNeed.enroll)),
        '/second-step/enroll?from=$from',
      );
      expect(
        at(_with(secondStep: SecondStepNeed.verify)),
        '/second-step?from=$from',
      );
      expect(at(_with(terms: TermsNeed.accept)), '/e/$_salon/terms?from=$from');
    });

    test('the terms never stop on themselves', () {
      expect(
        gateLocation(
          _with(terms: TermsNeed.accept),
          _salon,
          Uri.parse('/e/$_salon/terms?from=/e/$_salon/agenda'),
        ),
        isNull,
      );
    });

    test('the address of the salon alone opens her first screen', () {
      expect(
        gateLocation(_ok, _salon, Uri.parse('/e/$_salon')),
        '/e/$_salon/agenda',
      );
      expect(
        gateLocation(_ok, _salon, Uri.parse('/e/$_salon/')),
        '/e/$_salon/agenda',
      );
    });

    test('every route of a salon opened by its address passes the gate', () {
      for (final path in [
        'agenda',
        'appointments/a1',
        'reviews',
        'services',
        'team',
        'team/new',
        'hours',
        'time-off',
        'rules',
        'identity',
        'photos',
        'book',
        'clients',
        'clients/c1',
        'salon',
        'to-decide',
      ]) {
        final uri = Uri.parse('/e/$_salon/$path');
        expect(salonIdOf(uri), _salon, reason: path);
        expect(gateLocation(_ok, _salon, uri), isNull, reason: path);
        expect(
          gateLocation(_with(secondStep: SecondStepNeed.verify), _salon, uri),
          startsWith('/second-step?from='),
          reason: path,
        );
      }
    });

    test('addresses outside a salon are not gated', () {
      for (final path in [
        '/',
        '/sign-in',
        '/establishments',
        '/invite/i1',
        '/join?token=t',
        '/second-step',
        '/account/security',
        '/e',
        '/e/',
      ]) {
        expect(salonIdOf(Uri.parse(path)), isNull, reason: path);
      }
    });
  });

  group('AccessGate', () {
    late _MockEstablishments establishments;
    late AccessGate gate;
    var now = DateTime.utc(2026, 12, 7, 15);
    var ended = 0;

    setUp(() {
      now = DateTime.utc(2026, 12, 7, 15);
      ended = 0;
      establishments = _MockEstablishments();
      gate = AccessGate(
        establishments,
        clock: _MovingClock(() => now),
        onSessionEnded: () async => ended++,
      );
    });

    tearDown(() => gate.dispose());

    test('reads once while fresh, and again after', () async {
      when(() => establishments.getAccess(_salon))
          .thenAnswer((_) async => const Success(_ok));
      expect(await gate.redirect(agenda), isNull);
      expect(await gate.redirect(agenda), isNull);
      verify(() => establishments.getAccess(_salon)).called(1);
      now = now.add(const Duration(minutes: 2));
      expect(await gate.redirect(agenda), isNull);
      verify(() => establishments.getAccess(_salon)).called(1);
      expect(gate.current(_salon), _ok);
    });

    test('lets her through when the read fails', () async {
      when(() => establishments.getAccess(_salon))
          .thenAnswer((_) async => const Failure(NetworkFailure()));
      expect(await gate.redirect(agenda), isNull);
      expect(gate.current(_salon), isNull);
    });

    test('ignores addresses outside a salon', () async {
      expect(await gate.redirect(Uri.parse('/establishments')), isNull);
      verifyNever(() => establishments.getAccess(any()));
    });

    test('ends the session the database ended', () async {
      when(() => establishments.getAccess(_salon))
          .thenAnswer((_) async => Success(_with(sessionEnded: true)));
      expect(await gate.redirect(agenda), isNull);
      await Future<void>.delayed(Duration.zero);
      expect(ended, 1);
      expect(gate.current(_salon), isNull);
    });

    test('tells the router when the access changed or went', () async {
      var answer = const Success<SalonAccess>(_ok) as Result<SalonAccess>;
      when(() => establishments.getAccess(_salon))
          .thenAnswer((_) async => answer);
      var told = 0;
      gate.addListener(() => told++);
      await gate.refresh(_salon);
      expect(told, 0);
      await gate.refresh(_salon);
      expect(told, 0);
      answer = Success(_with(terms: TermsNeed.accept));
      await gate.refresh(_salon);
      expect(told, 1);
      answer = const Failure(NotFoundFailure());
      await gate.refresh(_salon);
      expect(told, 2);
      expect(gate.current(_salon), isNull);
      gate.forget();
    });

    test('shares a read already on its way', () async {
      when(() => establishments.getAccess(_salon))
          .thenAnswer((_) async => const Success(_ok));
      await Future.wait([gate.refresh(_salon), gate.refresh(_salon)]);
      verify(() => establishments.getAccess(_salon)).called(1);
    });

    test('the home of an owner of a salon in draft is the first steps', () {
      const draft = SalonAccess(
        role: MembershipRole.owner,
        establishmentStatus: EstablishmentStatus.draft,
      );
      expect(
        gateLocation(draft, _salon, Uri.parse('/e/$_salon')),
        '/e/$_salon/start',
      );
      expect(
        gateLocation(
          const SalonAccess(
            role: MembershipRole.manager,
            establishmentStatus: EstablishmentStatus.draft,
          ),
          _salon,
          Uri.parse('/e/$_salon'),
        ),
        '/e/$_salon/agenda',
      );
    });

    test('an owner of a salon in draft opens the first steps', () {
      expect(
        AccessGate.opensFirstSteps(
          const SalonAccess(
            role: MembershipRole.owner,
            establishmentStatus: EstablishmentStatus.draft,
          ),
        ),
        isTrue,
      );
      expect(AccessGate.opensFirstSteps(_ok), isFalse);
    });
  });
}

class _MovingClock implements Clock {
  _MovingClock(this._now);

  final DateTime Function() _now;

  @override
  DateTime nowUtc() => _now();
}
