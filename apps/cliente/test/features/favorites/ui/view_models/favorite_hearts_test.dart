import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_auth/horelia_auth.dart';
import 'package:horelia_cliente/features/favorites/ui/view_models/favorite_hearts.dart';
import 'package:horelia_core/horelia_core.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fake_favorites.dart';
import '../../../../helpers/recording_analytics.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late FakeFavoritesRepository favorites;
  late _MockAuthRepository auth;
  late RecordingAnalytics analytics;
  late FavoriteHearts hearts;

  void sessionIs(Result<AuthSession> session) =>
      when(() => auth.currentSession()).thenAnswer((_) async => session);

  setUp(() {
    favorites = FakeFavoritesRepository();
    auth = _MockAuthRepository();
    analytics = RecordingAnalytics();
    hearts = FavoriteHearts(favorites, auth, analytics: analytics);
    sessionIs(const Success(AuthSession.signedIn));
  });

  tearDown(() => favorites.dispose());

  Future<FavoriteTap> tap({bool isFavorite = false}) => hearts.tap(
    'studio',
    isFavorite: isFavorite,
    screen: FavoriteScreen.place,
  );

  test('chooses the opposite of the heart shown, and tells it', () async {
    expect(await tap(), FavoriteTap.done);
    expect(await tap(isFavorite: true), FavoriteTap.done);
    expect(favorites.calls, [
      (placeId: 'studio', favorite: true),
      (placeId: 'studio', favorite: false),
    ]);
    expect(analytics.described, [
      'favorite_set {favorite: true, screen: place}',
      'favorite_set {favorite: false, screen: place}',
    ]);
  });

  test('a guest, or no session read, keeps the place for later', () async {
    sessionIs(const Success(AuthSession.guest));
    expect(await tap(), FavoriteTap.needsSignIn);
    expect(hearts.pending, (placeId: 'studio'));

    sessionIs(const Failure(NetworkFailure()));
    expect(await tap(), FavoriteTap.needsSignIn);
    sessionIs(const Success(AuthSession.none));
    expect(await tap(), FavoriteTap.needsSignIn);
    expect(favorites.calls, isEmpty);
    expect(analytics.events, isEmpty);
  });

  test('a guest tapping a full heart has nothing to keep', () async {
    sessionIs(const Success(AuthSession.guest));
    expect(await tap(isFavorite: true), FavoriteTap.needsSignIn);
    expect(hearts.pending, isNull);
  });

  test('the sign-up still open comes first, then the place (FR-008)', () async {
    sessionIs(const Success(AuthSession.needsProfile));
    expect(await tap(), FavoriteTap.needsProfile);
    expect(hearts.pending, (placeId: 'studio'));

    sessionIs(const Success(AuthSession.signedIn));
    expect(await hearts.resume(screen: FavoriteScreen.place), FavoriteTap.done);
    expect(favorites.calls, [(placeId: 'studio', favorite: true)]);
    expect(hearts.pending, isNull);
  });

  test('back still without an account, the place is forgotten', () async {
    sessionIs(const Success(AuthSession.guest));
    await tap();
    expect(
      await hearts.resume(screen: FavoriteScreen.place),
      FavoriteTap.ignored,
    );
    expect(hearts.pending, isNull);
    expect(
      await hearts.resume(screen: FavoriteScreen.place),
      FavoriteTap.ignored,
    );
    expect(favorites.calls, isEmpty);
  });

  test('discard forgets the place', () async {
    sessionIs(const Success(AuthSession.guest));
    await tap();
    hearts.discard();
    expect(hearts.pending, isNull);
  });

  test('the refusals of the database become outcomes', () async {
    favorites.answer = (_, _) =>
        const Failure(ConflictFailure(code: ConflictCodes.profileIncomplete));
    expect(await tap(), FavoriteTap.needsProfile);
    expect(hearts.pending, (placeId: 'studio'));

    favorites.answer = (_, _) => const Failure(UnauthenticatedFailure());
    expect(await tap(), FavoriteTap.needsSignIn);
    expect(await tap(isFavorite: true), FavoriteTap.needsSignIn);

    favorites.answer = (_, _) => const Failure(
      ConflictFailure(code: ConflictCodes.favoritesLimitReached),
    );
    expect(await tap(), FavoriteTap.limitReached);

    favorites.answer = (_, _) =>
        const Failure(ConflictFailure(code: ConflictCodes.accountDeleted));
    expect(await tap(), FavoriteTap.failed);
  });

  test('saving after the sign-in can fail too', () async {
    sessionIs(const Success(AuthSession.guest));
    await tap();
    sessionIs(const Success(AuthSession.signedIn));
    favorites.answer = (_, _) => const Failure(NetworkFailure());
    expect(
      await hearts.resume(screen: FavoriteScreen.home),
      FavoriteTap.failed,
    );
    expect(analytics.described, [
      'favorite_set {favorite: true, screen: home}',
    ]);
  });
}
