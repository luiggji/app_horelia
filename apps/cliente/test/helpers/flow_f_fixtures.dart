import 'package:horelia_cliente/features/auth/domain/entities/auth_session.dart';
import 'package:horelia_cliente/features/establishment/domain/entities/place_summary.dart';
import 'package:horelia_cliente/features/notifications/domain/entities/notification_item.dart';
import 'package:horelia_cliente/features/profile/domain/entities/account.dart';
import 'package:horelia_core/horelia_core.dart';

/// Data for the tests of Favoritos, Notificações and Perfil, independent of
/// the demonstration data. "Now" is 10:00 of Friday, 20/11/2026, in São
/// Paulo (see `fixedClock` in `flow_b_fixtures.dart`).
final DateTime nowUtc = DateTime.utc(2026, 11, 20, 13);

ZonedDateTime _at(int day, int hour, [int minute = 0]) => ZonedDateTime.local(
  EstablishmentTimeZone.saoPaulo,
  2026,
  11,
  day,
  hour,
  minute,
);

T _parsed<T>(Result<T> result) => (result as Success<T>).value;

/// Three saved places, as on CLI-50: two with a free time today and one
/// only tomorrow.
final List<PlaceSummary> savedPlaces = [
  PlaceSummary(
    id: 'studio',
    slug: 'studio-bela-flor',
    name: 'Studio Bela Flor',
    nicheNames: const ['Cabelo', 'Unhas', 'Sobrancelhas'],
    distanceMeters: 450,
    latitude: -23.293,
    longitude: -50.0795,
    coverRef: 'assets/demo/lugar-studio-bela-flor.jpg',
    rating: 4.9,
    reviewCount: 128,
    nextFreeSlot: _at(20, 16, 30),
    isFavorite: true,
  ),
  PlaceSummary(
    id: 'dalia',
    slug: 'espaco-dalia',
    name: 'Espaço Dália',
    nicheNames: const ['Unhas', 'Estética', 'Massagem'],
    distanceMeters: 1200,
    latitude: -23.2905,
    longitude: -50.069,
    coverRef: 'assets/demo/lugar-espaco-dalia.jpg',
    rating: 4.8,
    reviewCount: 86,
    nextFreeSlot: _at(20, 17, 15),
    isFavorite: true,
  ),
  PlaceSummary(
    id: 'iris',
    slug: 'atelie-iris',
    name: 'Ateliê Íris',
    nicheNames: const ['Sobrancelhas', 'Cílios', 'Maquiagem'],
    distanceMeters: 2300,
    latitude: -23.2915,
    longitude: -50.093,
    coverRef: 'assets/demo/lugar-atelie-iris.jpg',
    rating: 4.7,
    reviewCount: 42,
    nextFreeSlot: _at(21, 9),
    isFavorite: true,
  ),
];

/// The notifications of CLI-51: two of today, not read, and three of the
/// week.
final List<NotificationItem> notifications = [
  NotificationItem(
    id: 'confirmed',
    kind: NotificationKind.appointmentConfirmed,
    title: 'Horário confirmado',
    body: 'O Studio Bela Flor confirmou sexta, 20 de novembro, às 15:00.',
    sentAt: _at(20, 9, 50),
    appointmentId: 'a1',
    placeSlug: 'studio-bela-flor',
  ),
  NotificationItem(
    id: 'waitlist',
    kind: NotificationKind.waitlistOpening,
    title: 'Abriu uma vaga',
    body:
        'O Espaço Dália tem horário sábado, às 10:00. Quem confirmar '
        'primeiro fica com ele.',
    sentAt: _at(20, 9),
    placeSlug: 'espaco-dalia',
  ),
  NotificationItem(
    id: 'reminder',
    kind: NotificationKind.appointmentReminder,
    title: 'Lembrete do seu horário',
    body: 'Amanhã, às 16:00: Manicure em gel no Studio Bela Flor.',
    sentAt: _at(16, 16),
    read: true,
    appointmentId: 'a0',
  ),
  NotificationItem(
    id: 'review',
    kind: NotificationKind.reviewRequest,
    title: 'Como foi?',
    body: 'Conte como foi a sua manicure no Studio Bela Flor.',
    sentAt: _at(17, 18, 30),
    read: true,
    appointmentId: 'a0',
  ),
  NotificationItem(
    id: 'care',
    kind: NotificationKind.careReminder,
    title: 'Hora de cuidar dos cílios',
    body: 'Faz 18 dias. O Ateliê Íris indica a manutenção a cada 21.',
    sentAt: _at(15, 10),
    read: true,
    placeSlug: 'atelie-iris',
  ),
];

/// The account of the V2 screens (CLI-60, CLI-61).
final Account marina = Account(
  name: _parsed(PersonName.parse('Marina Souza')),
  phone: _parsed(BrazilianMobilePhone.parse('43 99812-3456')),
  email: 'marina@email.com',
  photoRef: 'assets/demo/avatar-marina.jpg',
  signInMethods: const {SignInMethod.google, SignInMethod.emailCode},
);

/// What deleting her account undoes (CLI-64).
const AccountDeletionSummary marinaDeletion = AccountDeletionSummary(
  firstName: 'Marina',
  upcomingAppointments: 2,
  email: 'marina@email.com',
);
