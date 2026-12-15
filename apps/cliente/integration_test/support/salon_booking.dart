import 'package:patrol/patrol.dart';

import 'agenda.dart';
import 'bridge.dart';
import 'entry.dart';

/// What the app side of E62 and E63 (spec 008) shares: Lívia of the seed
/// (supabase/seed.sql, "Spec 008"), with the app, her records at Studio
/// Bela Flor, the notices the salon sends her and, for E2E_CROSS=solo, the
/// calls the web side makes. Only the local stack. The web side is
/// apps/negocios/integration_test/support/bela_flor.dart.

const String liviaEmail = 'livia.local@horelia.test';
const String liviaProfileId = '5eed0008-0000-4000-8000-000000000001';
const String liviaPhone = '+5543999990000';
const String biaId = '5eed0004-0000-4000-8000-00000000f103';
const String blowDryId = '5eed0004-0000-4000-8000-000000000102';
const String blowDryName = 'Escova modelada';

/// The first days of the windows of E62 and E63, the same as the web side
/// (`Window008`): Bia's agenda from there on, where Lívia has nothing.
const int e62Window = 20;
const int e63Window = 50;

/// Signs Lívia in with the code of her e-mail and waits for Início.
Future<void> signInLivia(PatrolIntegrationTester $) async {
  await signInExisting($, liviaEmail);
  // Her account already exists: only the offer of notifications, never the
  // location (spec 006, P1).
  await skipNotificationsOffer($);
}

/// Her record (her account) at Bela Flor.
Future<String> liviaRecord() async =>
    '${await Bridge.value('''
  select c.id from public.clients c
  where c.establishment_id = '$salonId' and c.profile_id = '$liviaProfileId'
''')}';

/// Delivers now the notices of the salon to Lívia that wait for their
/// time (the round of the minute would, out of the quiet hours).
Future<void> deliverNotices() => Bridge.sql('''
  update public.notifications set deliver_at = now()
  where recipient_profile_id = '$liviaProfileId' and status = 'scheduled';
  select private.deliver_due_notifications(now());
''');

/// The title of her newest notice of [kind], once it is delivered.
Future<String> noticeTitle(String kind) async {
  final deadline = DateTime.now().add(const Duration(minutes: 2));
  while (true) {
    await deliverNotices();
    final title = await Bridge.value('''
      select n.title from public.notifications n
      where n.recipient_profile_id = '$liviaProfileId' and n.kind = '$kind'
        and n.status = 'delivered'
      order by n.delivered_at desc limit 1
    ''');
    if (title != null) return '$title';
    if (DateTime.now().isAfter(deadline)) {
      throw StateError('no notice $kind delivered to Lívia');
    }
    await Future<void>.delayed(const Duration(seconds: 1));
  }
}

/// The start of [appointmentId] in the salon, as the app shows it (`14:30`).
Future<String> salonTimeOf(String appointmentId) async =>
    '${await Bridge.value('''
  select to_char(a.starts_at at time zone '$salonZone', 'HH24:MI')
  from public.appointments a where a.id = '$appointmentId'
''')}';

/// The first free start, from [fromDays] days on, of [serviceId] with Bia
/// on a day where Bia and Lívia have nothing; with [last], the last start
/// of that day instead.
Future<String> freeStart({
  required int fromDays,
  String serviceId = haircutId,
  String? day,
  bool last = false,
}) async {
  final lines = '[{"service_id": "$serviceId", "staff_member_id": "$biaId"}]';
  final days = day == null
      ? '''
        select d.day from generate_series(
          private.local_date(now(), '$salonZone') + $fromDays,
          private.local_date(now(), '$salonZone') + ${fromDays + 60},
          interval '1 day') as g (at)
        cross join lateral (select g.at::date as day) as d
        where not exists (
          select 1 from public.agenda_blocks b
          where b.active and b.staff_member_id = '$biaId'
            and b.period && tstzrange(
              private.local_day_start(d.day, '$salonZone'),
              private.local_day_start(d.day + 1, '$salonZone'), '[)'))
        and not exists (
          select 1 from public.appointments a
          join public.clients c on c.id = a.client_id
          where (c.profile_id = '$liviaProfileId' or c.phone_e164 = '$liviaPhone')
            and a.status in ('confirmed', 'attendance_confirmed')
            and private.local_date(a.starts_at, '$salonZone') = d.day)
      '''
      : "select '$day'::date as day";
  final start = await Bridge.value('''
    select ${last ? 'max' : 'min'}(s.starts_at)::text
    from ($days) as d
    cross join lateral private.compute_slots(
      '$salonId'::uuid,
      array(select l from private.resolve_booking_lines(
        '$salonId'::uuid, '$lines'::jsonb) as l),
      d.day, d.day, now()) as s
    where private.local_date(s.starts_at, '$salonZone') = (
      select min(x.day) from ($days) as x
      where exists (
        select 1 from private.compute_slots(
          '$salonId'::uuid,
          array(select l from private.resolve_booking_lines(
            '$salonId'::uuid, '$lines'::jsonb) as l),
          x.day, x.day, now())))
  ''');
  if (start == null) throw StateError('no free start of Bia');
  return '$start';
}

/// E2E_CROSS=solo, E62: the salon books a haircut with Bia for Lívia, by
/// the function the web calls, as its owner. Returns the appointment.
Future<String> bookAsSalon() async {
  final record = await liviaRecord();
  final starts = await freeStart(fromDays: e62Window);
  await callAs(salonOwnerId, '''
    public.book_appointment_by_establishment('$salonId'::uuid,
      '$record'::uuid,
      '[{"service_id": "$haircutId", "staff_member_id": "$biaId"}]'::jsonb,
      '$starts'::timestamptz, gen_random_uuid())
  ''');
  return '${await Bridge.value('''
    select a.id from public.appointments a
    where a.client_id = '$record' and a.source = 'establishment'
    order by a.created_at desc limit 1
  ''')}';
}

/// E2E_CROSS=solo, E62: the salon moves [appointmentId] to the last free
/// start of its day, as its owner.
Future<void> moveAsSalon(String appointmentId) async {
  final day = await Bridge.value('''
    select private.local_date(a.starts_at, '$salonZone')::text
    from public.appointments a where a.id = '$appointmentId'
  ''');
  final starts = await freeStart(fromDays: 0, day: '$day', last: true);
  await callAs(salonOwnerId, '''
    public.reschedule_appointment_by_establishment('$appointmentId'::uuid,
      (select jsonb_agg(jsonb_build_object('item_id', i.id,
        'staff_member_id', i.staff_member_id))
       from public.appointment_items i
       where i.appointment_id = '$appointmentId'),
      '$starts'::timestamptz)
  ''');
}

/// E2E_CROSS=solo, E63: the record of paper with her phone (the one of the
/// seed while it is not merged, or a new one), a time to come on it, and
/// the request of the salon to join it to hers, as its owner. The same as
/// `paperRecord` of the web side. Returns the request and the time.
Future<({String request, String appointment})> requestAsSalon() async {
  final mark = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  var record = await Bridge.value('''
    select c.id from public.clients c
    where c.establishment_id = '$salonId' and c.profile_id is null
      and c.phone_e164 = '$liviaPhone'
  ''');
  record ??= await Bridge.sql('''
    with made as (
      insert into public.clients (establishment_id, full_name, phone_e164,
        created_by, first_booked_at)
      values ('$salonId', 'Lívia (caderno) $mark', '$liviaPhone',
        '$salonOwnerId', now() - interval '30 days')
      returning id
    )
    select id from made
  ''');
  await Bridge.sql('''
    update public.client_merge_requests set status = 'cancelled'
    where unlinked_client_id = '$record' and status = 'pending'
  ''');
  var appointment = await Bridge.value('''
    select a.id from public.appointments a
    where a.client_id = '$record' and a.status = 'confirmed'
      and a.starts_at > now()
    order by a.starts_at limit 1
  ''');
  if (appointment == null) {
    final starts = await freeStart(fromDays: e63Window, serviceId: blowDryId);
    await callAs(salonOwnerId, '''
      public.book_appointment_by_establishment('$salonId'::uuid,
        '$record'::uuid,
        '[{"service_id": "$blowDryId", "staff_member_id": "$biaId"}]'::jsonb,
        '$starts'::timestamptz, gen_random_uuid())
    ''');
    appointment = await Bridge.value('''
      select a.id from public.appointments a
      where a.client_id = '$record' order by a.created_at desc limit 1
    ''');
  }
  final linked = await liviaRecord();
  await callAs(
    salonOwnerId,
    "public.request_client_merge('$record'::uuid, '$linked'::uuid)",
  );
  final request = await Bridge.value('''
    select r.id from public.client_merge_requests r
    where r.unlinked_client_id = '$record' and r.status = 'pending'
  ''');
  return (request: '$request', appointment: '$appointment');
}
