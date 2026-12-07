import 'dart:convert';
import 'dart:io';

/// The sample answers of the database functions, in
/// `supabase/tests/fixtures/rpc` (spec 008, T012: written by hand until the
/// database of the spec generates them).
const String rpcFixturesDir = '../../supabase/tests/fixtures/rpc';

/// The JSON of the sample answer [name] (without `.json`).
Object? rpcFixture(String name) {
  final file = File('$rpcFixturesDir/$name.json');
  if (!file.existsSync()) throw StateError('missing fixture $name.json');
  return jsonDecode(file.readAsStringSync());
}
