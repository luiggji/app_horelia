import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late RecentSearchesStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = RecentSearchesStore();
  });

  test('starts empty', () async {
    expect(await store.read(), isEmpty);
  });

  test('keeps the newest first, the same words once', () async {
    await store.remember('escova');
    await store.remember('Unhas');
    await store.remember(' Escova ');

    expect(await store.read(), ['Escova', 'Unhas']);
  });

  test('keeps up to six and forgets the oldest', () async {
    for (final query in ['a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7']) {
      await store.remember(query);
    }

    expect(await store.read(), ['a7', 'a6', 'a5', 'a4', 'a3', 'a2']);
  });

  test('an empty search is not kept', () async {
    await store.remember('   ');

    expect(await store.read(), isEmpty);
  });

  test('"Limpar" forgets them all', () async {
    await store.remember('escova');
    await store.clear();

    expect(await store.read(), isEmpty);
  });
}
