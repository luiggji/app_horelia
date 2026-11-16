// Coverage gate for the workspace (CLAUDE.md, section 11).
//
// Reads `coverage/lcov.info` of every workspace package that has a `test/`
// folder and fails when line coverage is below the minimum:
// - `packages/horelia_core` and `packages/horelia_data`: the whole `lib/`;
// - any other package or app: only files under `domain/` and `presentation/`.
//
// Run from the repository root: `dart run tools/quality/check_coverage.dart`
// (usually through `melos run test:coverage`).
import 'dart:io';

const double minimumPercent = 80;
const Set<String> wholeLibraryPackages = {
  'packages/horelia_core',
  'packages/horelia_data',
};

void main() {
  final packages = _workspacePackages(File('pubspec.yaml'));
  var failed = false;
  var checked = 0;

  for (final package in packages) {
    if (!Directory('$package/test').existsSync()) continue;

    final report = File('$package/coverage/lcov.info');
    if (!report.existsSync()) {
      stderr.writeln('$package: has tests but no coverage/lcov.info.');
      failed = true;
      continue;
    }

    final wholeLibrary = wholeLibraryPackages.contains(package);
    final totals = _lineTotals(report, wholeLibrary: wholeLibrary);
    if (totals.found == 0) {
      stdout.writeln('$package: no files under the coverage rule yet.');
      continue;
    }

    checked++;
    final percent = totals.hit * 100 / totals.found;
    final scope = wholeLibrary ? 'lib' : 'domain + presentation';
    final status = percent >= minimumPercent ? 'ok' : 'BELOW $minimumPercent%';
    stdout.writeln(
      '$package ($scope): ${percent.toStringAsFixed(1)}% '
      '(${totals.hit}/${totals.found} lines) $status',
    );
    if (percent < minimumPercent) failed = true;
  }

  if (checked == 0 && !failed) {
    stdout.writeln('No package with tests yet: nothing to check.');
  }
  if (failed) exitCode = 1;
}

/// Package paths listed under `workspace:` in the root pubspec.
List<String> _workspacePackages(File pubspec) {
  final packages = <String>[];
  var inWorkspace = false;
  for (final line in pubspec.readAsLinesSync()) {
    if (line.startsWith('workspace:')) {
      inWorkspace = true;
      continue;
    }
    if (!inWorkspace) continue;
    final trimmed = line.trim();
    if (trimmed.startsWith('- ')) {
      packages.add(trimmed.substring(2).trim());
    } else if (trimmed.isNotEmpty && !trimmed.startsWith('#')) {
      break;
    }
  }
  return packages;
}

/// Sums found and hit lines of the files that fall under the rule.
({int found, int hit}) _lineTotals(File report, {required bool wholeLibrary}) {
  var found = 0;
  var hit = 0;
  var include = false;

  for (final line in report.readAsLinesSync()) {
    if (line.startsWith('SF:')) {
      final path = _libraryPath(line.substring(3));
      include =
          path != null &&
          (wholeLibrary ||
              path.contains('/domain/') ||
              path.contains('/presentation/'));
    } else if (include && line.startsWith('DA:')) {
      final fields = line.substring(3).split(',');
      found++;
      if ((int.tryParse(fields[1]) ?? 0) > 0) hit++;
    }
  }
  return (found: found, hit: hit);
}

/// Path relative to the package, starting at `lib/`, or null outside `lib/`.
String? _libraryPath(String sourceFile) {
  final normalized = sourceFile.replaceAll(r'\', '/');
  if (normalized.startsWith('lib/')) return normalized;
  final index = normalized.lastIndexOf('/lib/');
  return index == -1 ? null : normalized.substring(index + 1);
}
