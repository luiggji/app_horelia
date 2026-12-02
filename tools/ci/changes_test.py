"""Tests of tools/ci/changes.py: python3 -m unittest discover -s tools/ci -p '*_test.py'."""

import unittest

import changes

FILTERS = """
flutter:
  - 'apps/**'
  - 'packages/**'
  - '!**/*.md'
android:
  - 'apps/cliente/**'
  - 'packages/**'
  - 'tools/quality/check_android_permissions*.sh'
  - '!apps/cliente/test/**'
  - '!packages/*/test/**'
  - '!**/*.md'
"""

ALL_OK = {
    "checks / changes": "success",
    "checks / gitleaks": "success",
    "checks / flutter": "success",
    "checks / supabase": "skipped",
    "checks / functions": "success",
    "commits": "failure",
    "android": "skipped",
    "migrations": "skipped",
    "functions-deploy": "failure",
}


class FiltersTest(unittest.TestCase):
    def setUp(self):
        self.filters = changes.parse_filters(FILTERS)

    def test_parses_areas_and_negations(self):
        self.assertEqual(self.filters["flutter"], ["apps/**", "packages/**", "!**/*.md"])
        self.assertEqual(len(self.filters["android"]), 6)

    def test_markdown_only_matches_nothing(self):
        files = ["docs/a.md", "specs/007/spec.md", "apps/cliente/README.md", "CLAUDE.md"]
        self.assertFalse(changes.area_matches(files, self.filters["flutter"]))
        self.assertFalse(changes.area_matches(files, self.filters["android"]))

    def test_tests_run_flutter_but_not_android(self):
        files = ["packages/horelia_ui/test/goldens/button.png", "apps/cliente/test/a_test.dart"]
        self.assertTrue(changes.area_matches(files, self.filters["flutter"]))
        self.assertFalse(changes.area_matches(files, self.filters["android"]))

    def test_code_runs_android(self):
        self.assertTrue(changes.area_matches(["apps/cliente/lib/main.dart"], self.filters["android"]))
        self.assertTrue(
            changes.area_matches(["tools/quality/check_android_permissions.sh"], self.filters["android"])
        )

    def test_single_star_stops_at_slash(self):
        self.assertFalse(changes.area_matches(["packages/a/b/test/x.dart"], ["!packages/*/test/**"]))
        self.assertTrue(changes.area_matches(["packages/a/b/test/x.dart"], ["packages/**", "!packages/*/test/**"]))


class ProvenTest(unittest.TestCase):
    def test_success_proves(self):
        self.assertTrue(changes.proven("flutter", ALL_OK, "failure"))

    def test_failure_does_not_prove(self):
        self.assertFalse(changes.proven("deploy", ALL_OK, "failure"))

    def test_skipped_with_nothing_to_do_proves(self):
        self.assertTrue(changes.proven("supabase", ALL_OK, "failure"))
        self.assertTrue(changes.proven("android", ALL_OK, "failure"))
        self.assertTrue(changes.proven("migrations", ALL_OK, "failure"))

    def test_skipped_after_failed_checks_does_not_prove(self):
        jobs = dict(ALL_OK, **{"checks / supabase": "failure"})
        self.assertFalse(changes.proven("android", jobs, "failure"))
        self.assertFalse(changes.proven("migrations", jobs, "failure"))
        self.assertFalse(changes.proven("deploy", dict(jobs, **{"functions-deploy": "skipped"}), "failure"))

    def test_deploy_skipped_after_failed_migrations_does_not_prove(self):
        jobs = dict(ALL_OK, **{"migrations": "failure", "functions-deploy": "skipped"})
        self.assertFalse(changes.proven("deploy", jobs, "failure"))
        self.assertTrue(changes.proven("deploy", dict(jobs, migrations="skipped"), "failure"))

    def test_cancelled_run_proves_only_what_passed(self):
        self.assertFalse(changes.proven("android", ALL_OK, "cancelled"))
        self.assertTrue(changes.proven("flutter", ALL_OK, "cancelled"))

    def test_missing_job_does_not_prove(self):
        self.assertFalse(changes.proven("deploy", {"checks / changes": "success"}, "success"))


if __name__ == "__main__":
    unittest.main()
