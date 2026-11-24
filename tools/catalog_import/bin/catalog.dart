import 'dart:io';

import 'package:horelia_catalog_import/horelia_catalog_import.dart';

/// `dart run bin/catalog.dart <comando>`: the catalog import of the beta
/// (spec 004, US-025). See the README of the package.
Future<void> main(List<String> args) async {
  exitCode = await CatalogCommandRunner().run(args);
}
