// The 30 searches of SC-007 (spec 004, quickstart.md section 4): each one,
// with an accent missing, the case changed or a typo, brings the expected
// salon on the first page of the Descobrir.
//
// The list is the one of the pgTAP 114 (supabase/tests/database/
// 114_search.test.sql), checked here line by line so the two never drift.
// The searches themselves go through `SupabaseSearchRepository` (the real
// request, DTO and mapper) against the local database, with the scenario of
// the 114 loaded in a transaction that is rolled back at the end. That part
// runs only with the local stack up (`npx supabase db start`) and
//
//   HORELIA_SC007_DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres
//
// set; it never runs against anything but 127.0.0.1 or localhost.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:horelia_cliente/features/discover/data/repositories/supabase_search_repository.dart';
import 'package:horelia_cliente/features/discover/data/services/recent_searches_store.dart';
import 'package:horelia_cliente/features/discover/domain/entities/search_filters.dart';
import 'package:horelia_cliente/features/establishment/data/services/public_catalog_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../helpers/catalog_fixtures.dart';

/// The 30 searches and the salons of the scenario each must bring, by their
/// number in the 114 (salon 1 is Studio Bela Flor, 10 Espaço Dália, 19
/// Ateliê Íris).
const List<(String, List<int>)> sc007Searches = [
  ('progressiva', [1]),
  ('PROGRESSIVA', [1]),
  ('estetica', [2, 3]),
  ('manicuri', [4]),
  ('pedicuri', [5]),
  ('sobrancelha', [6]),
  ('sombrancelha', [6]),
  ('cilios', [7]),
  ('cilio', [7]),
  ('depilacao', [8, 9]),
  ('escovas', [10]),
  ('escova modelada', [10]),
  ('unha em gel', [11]),
  ('alongamento de unha', [12]),
  ('limpesa de pele', [2]),
  ('luses', [13]),
  ('balayage', [13]),
  ('trança', [14]),
  ('tranca', [14]),
  ('box braids', [14]),
  ('micropigmentacao', [15]),
  ('microbleding', [15]),
  ('bronze', [16]),
  ('visagismo', [17]),
  ('podologa', [18]),
  ('drenagem', [3, 19]),
  ('massagem relaxante', [20]),
  ('studio bela flor', [1]),
  ('espaco dalia', [10]),
  ('atelie iris', [19]),
];

/// The id of salon [number] in the scenario of the 114.
String _salonId(int number) =>
    '1e100000-0000-4000-8000-0000000000${number.toString().padLeft(2, '0')}';

/// The pgTAP file, from `apps/cliente` (where `flutter test` runs).
const String _pgTap = '../../supabase/tests/database/114_search.test.sql';
const String _helpers = '../../supabase/tests/database/001_helpers.test.sql';

void main() {
  test('the list is the one of the pgTAP 114, in the same order', () {
    final sql = File(_pgTap).readAsStringSync();
    final line = RegExp(
      r"select ok\(tests\.found114\('([^']*)', array\[([\d, ]+)\]\), "
      r"'(\d+)\. ",
    );
    final inPgTap = [
      for (final match in line.allMatches(sql))
        (
          int.parse(match.group(3)!),
          match.group(1)!,
          [for (final n in match.group(2)!.split(',')) int.parse(n.trim())],
        ),
    ];

    expect(inPgTap, hasLength(30));
    for (var i = 0; i < 30; i++) {
      final (number, query, expected) = inPgTap[i];
      expect(number, i + 1);
      expect(sc007Searches[i].$1, query, reason: 'search ${i + 1}');
      expect(sc007Searches[i].$2, expected, reason: 'search ${i + 1}');
    }
  });

  final dbUrl = Platform.environment['HORELIA_SC007_DB_URL'];
  final local =
      dbUrl != null &&
      RegExp(r'@(127\.0\.0\.1|localhost):\d+/').hasMatch(dbUrl);

  group(
    'against the local database',
    skip: local
        ? false
        : 'needs the local stack and HORELIA_SC007_DB_URL '
              '(127.0.0.1 or localhost)',
    () {
      late _Psql psql;
      late SupabaseSearchRepository repository;

      setUpAll(() async {
        // The helpers of the pgTAP (tests schema), as `supabase test db`
        // installs them: local only, by the guard of the file itself.
        final install = await Process.run('psql', [
          dbUrl!,
          '-X',
          '-q',
          '-v',
          'ON_ERROR_STOP=1',
          '-c',
          'create extension if not exists pgtap with schema extensions',
          '-f',
          _helpers,
        ]);
        expect(install.exitCode, 0, reason: '${install.stderr}');

        psql = await _Psql.open(dbUrl);
        // The scenario of the 114, in a transaction rolled back at the end.
        final sql = File(_pgTap).readAsStringSync();
        final start = sql.indexOf('select plan(');
        final end = sql.indexOf('-- The 30 searches of SC-007.');
        final scenario = sql
            .substring(sql.indexOf('\n', start) + 1, end)
            .replaceFirst('select tests.act_as_anon();', '')
            .trim();
        await psql.run('begin');
        await psql.run('set client_min_messages = warning');
        await psql.run(scenario.substring(0, scenario.length - 1));
        // As the app calls it: the anonymous role.
        await psql.run('select tests.act_as_anon()');

        SharedPreferences.setMockInitialValues({});
        repository = SupabaseSearchRepository(
          catalog: PublicCatalogService(psql.rpc),
          mapper: testCatalogMapper(),
          recent: RecentSearchesStore(),
        );
      });

      tearDownAll(() async {
        await psql.close();
      });

      for (var i = 0; i < sc007Searches.length; i++) {
        final (query, expected) = sc007Searches[i];
        test('${i + 1}. $query', () async {
          final result = await repository.search(query, const SearchFilters());

          final found = [
            for (final place in result.valueOrNull!.places) place.id,
          ];
          for (final number in expected) {
            expect(found, contains(_salonId(number)), reason: query);
          }
        });
      }
    },
  );
}

/// One `psql` session kept open, so the scenario and the searches share its
/// transaction. Each statement answers one line (`-At`).
class _Psql {
  _Psql._(this._process, this._lines);

  static Future<_Psql> open(String url) async {
    final process = await Process.start('psql', [
      url,
      '-X',
      '-q',
      '-At',
      '-v',
      'ON_ERROR_STOP=1',
    ]);
    final lines = StreamIterator(
      process.stdout.transform(utf8.decoder).transform(const LineSplitter()),
    );
    process.stderr.transform(utf8.decoder).listen(stderr.write);
    return _Psql._(process, lines);
  }

  final Process _process;
  final StreamIterator<String> _lines;
  int _marks = 0;

  /// Runs [statement] and returns what it printed.
  Future<String> run(String statement) async {
    final mark = 'sc007-mark-${_marks++}';
    _process.stdin
      ..writeln('$statement;')
      ..writeln("select '$mark';");
    final out = StringBuffer();
    while (await _lines.moveNext()) {
      if (_lines.current == mark) return out.toString();
      out.writeln(_lines.current);
    }
    throw StateError('psql ended: $out');
  }

  /// A [CatalogRpc] that calls the function in this session.
  Future<Object?> rpc(String function, Map<String, Object?> params) async {
    final args = [
      for (final MapEntry(:key, :value) in params.entries)
        '$key => ${_literal(value)}',
    ].join(', ');
    final out = await run('select public.$function($args)::text');
    return jsonDecode(out.trim());
  }

  static String _literal(Object? value) => switch (value) {
    null => 'null',
    final bool b => '$b',
    final num n => '$n',
    final String s => "'${s.replaceAll("'", "''")}'",
    final List<Object?> list =>
      "array[${list.map(_literal).join(', ')}]::uuid[]",
    _ => throw ArgumentError.value(value),
  };

  Future<void> close() async {
    _process.stdin.writeln('rollback;');
    await _process.stdin.close();
    await _process.exitCode;
  }
}
