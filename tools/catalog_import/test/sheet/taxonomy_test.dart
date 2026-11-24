import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';
import 'package:test/test.dart';

/// The taxonomy of the tool is a copy of the load of the migration C1: they
/// must not drift apart.
void main() {
  test('niches and service types equal the load of the migration', () {
    final sql = File(
      '../../supabase/migrations/20261124190000_add_catalog_types_and_taxonomy.sql',
    ).readAsStringSync();
    final nicheBlock = sql.substring(
      sql.indexOf('insert into public.niches'),
      sql.indexOf('with t (niche_code'),
    );
    final typeBlock = sql.substring(
      sql.indexOf('with t (niche_code'),
      sql.indexOf('insert into public.service_types'),
    );
    final sqlNiches = [
      for (final m in RegExp(
        r"\('([a-z-]+)', '([^']+)', \d+\)",
      ).allMatches(nicheBlock))
        (code: m.group(1)!, name: m.group(2)!),
    ];
    final sqlTypes = <String, List<String>>{};
    for (final m in RegExp(
      r"\('([a-z-]+)', \d+, '([^']+)', ",
    ).allMatches(typeBlock)) {
      (sqlTypes[m.group(1)!] ??= []).add(m.group(2)!);
    }
    expect(niches, sqlNiches);
    expect(serviceTypes, sqlTypes);
    expect(niches, hasLength(15));
    for (final types in serviceTypes.values) {
      expect(types.last, 'Outro');
    }
  });
}
