import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:horelia_negocios/features/access/domain/entities/membership.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_agenda.dart';
import 'package:horelia_negocios/features/agenda/domain/entities/salon_date.dart';
import 'package:horelia_negocios/features/agenda/domain/repositories/salon_agenda_repository.dart';
import 'package:horelia_negocios/features/clients/domain/entities/salon_client.dart';
import 'package:horelia_negocios/features/clients/domain/use_cases/load_clients_page.dart';
import 'package:mocktail/mocktail.dart';

import '../fake_clients_repository.dart';

class _MockAgenda extends Mock implements SalonAgendaRepository;

class _MockAgendaData extends Mock implements SalonAgenda;

const _livia = SalonClient(id: 'c1', name: 'Lívia', hasApp: true);
const _cursor = ClientsCursor(clientId: 'c1');

void main() {
  final manaus = EstablishmentTimeZone.parse('America/Manaus').valueOrNull!;
  final cuiaba = EstablishmentTimeZone.parse('America/Cuiaba').valueOrNull!;
  late FakeClientsRepository clients;
  late _MockAgenda agenda;

  setUpAll(() {
    registerFallbackValue(const SalonDate(2026, 11, 27));
    registerFallbackValue(AgendaView.day);
  });

  setUp(() {
    clients = FakeClientsRepository()
      ..listResult = const Success(ClientsPage(items: [_livia], next: _cursor));
    agenda = _MockAgenda();
  });

  void agendaAnswers(Result<SalonAgenda> result) => when(
    () => agenda.agenda(
      establishmentId: any(named: 'establishmentId'),
      from: any(named: 'from'),
      view: any(named: 'view'),
      staffMemberId: any(named: 'staffMemberId'),
    ),
  ).thenAnswer((_) async => result);

  SalonAgenda agendaIn(EstablishmentTimeZone zone) {
    final data = _MockAgendaData();
    when(() => data.establishment).thenReturn(
      AgendaEstablishment(
        id: 'e1',
        name: 'Studio Manaus',
        zone: zone,
        status: EstablishmentStatus.approved,
      ),
    );
    return data;
  }

  LoadClientsPage build() => LoadClientsPage(
    clients: clients,
    agenda: agenda,
    clock: FixedClock(DateTime.utc(2026, 11, 28, 2)),
  );

  test('the zone of the agenda, read once, on the day of the clock', () async {
    agendaAnswers(Success(agendaIn(manaus)));
    final load = build();
    final first = await load('e1', query: 'li', limit: 10);
    expect(first.valueOrNull?.items, [_livia]);
    expect(first.valueOrNull?.next, _cursor);
    expect(first.valueOrNull?.zone, manaus);
    expect(clients.lastQuery, 'li');
    final second = await load('e1', cursor: _cursor);
    expect(second.valueOrNull?.zone, manaus);
    expect(clients.lastCursor, _cursor);
    verify(
      () => agenda.agenda(
        establishmentId: 'e1',
        from: const SalonDate(2026, 11, 28),
        view: AgendaView.day,
      ),
    ).called(1);
  });

  test('a zone in the list is kept and the agenda is not read', () async {
    clients.listResult = Success(
      ClientsPage(items: const [_livia], zone: cuiaba),
    );
    final result = await build()('e1');
    expect(result.valueOrNull?.zone, cuiaba);
    verifyNever(
      () => agenda.agenda(
        establishmentId: any(named: 'establishmentId'),
        from: any(named: 'from'),
        view: any(named: 'view'),
        staffMemberId: any(named: 'staffMemberId'),
      ),
    );
  });

  test('without the zone the page fails, never in a zone made up', () async {
    agendaAnswers(const Failure(NetworkFailure()));
    final result = await build()('e1');
    expect(result, const Failure<ClientsPage>(NetworkFailure()));
  });

  test('a failure of the list is returned as it is', () async {
    clients.listResult = const Failure(NotFoundFailure());
    final result = await build()('e1');
    expect(result, const Failure<ClientsPage>(NotFoundFailure()));
  });
}
