"""Tests of tools/ci/changes.py: python3 -m unittest discover -s tools/ci -p '*_test.py'."""

import io
import json
import os
import re
import subprocess
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout
from pathlib import Path
from unittest import mock

import changes

ROOT = Path(__file__).resolve().parents[2]


def workflow_filters() -> str:
    """The FILTERS block of checks.yml, as the job passes it."""
    text = (ROOT / ".github/workflows/checks.yml").read_text()
    block = re.search(r"FILTERS: \|\n((?:            .*\n|\n)+?)        run:", text).group(1)
    return "\n".join(line[12:] for line in block.splitlines())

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
        self.assertEqual(self.filters["flutter"], [*changes.EVERY_AREA, "apps/**", "packages/**", "!**/*.md"])
        self.assertEqual(len(self.filters["android"]), 6 + len(changes.EVERY_AREA))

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


class WorkflowFiltersTest(unittest.TestCase):
    """The real FILTERS of checks.yml (review of 02/12/2026, findings 1, 4 and 5)."""

    def setUp(self):
        self.filters = changes.parse_filters(workflow_filters())

    def areas(self, *files):
        return {area for area, globs in self.filters.items() if changes.area_matches(list(files), globs)}

    def test_every_area_is_declared(self):
        self.assertEqual(set(self.filters), set(changes.PROOF_JOBS))

    def test_rpc_fixtures_run_flutter_functions_and_supabase(self):
        # Contract tests of both apps, tools/catalog_import and the deno tests read them.
        self.assertEqual(
            self.areas("supabase/tests/fixtures/rpc/get_notification_preferences.json"),
            {"flutter", "supabase", "functions"},
        )

    def test_migrations_run_flutter_too(self):
        # tools/catalog_import/test reads migration files.
        self.assertEqual(
            self.areas("supabase/migrations/20261202120000_add_review_types.sql"),
            {"flutter", "supabase", "migrations"},
        )

    def test_config_toml_redeploys_the_functions(self):
        self.assertEqual(self.areas("supabase/config.toml"), {"supabase", "functions", "deploy"})

    def test_detection_and_workflows_run_every_area(self):
        for path in ("tools/ci/changes.py", ".github/workflows/checks.yml", ".github/workflows/main.yml"):
            self.assertEqual(self.areas(path), set(changes.PROOF_JOBS), path)

    def test_documentation_runs_nothing(self):
        self.assertEqual(self.areas("docs/ROADMAP.md", "specs/007/spec.md", "CLAUDE.md", "tools/ci/README.md")
                         - {"migrations", "functions", "deploy"}, set())
        self.assertEqual(self.areas("docs/ROADMAP.md", "specs/007/spec.md", "CLAUDE.md"), set())

    def test_markdown_inside_functions_is_formatted_by_deno(self):
        self.assertEqual(self.areas("supabase/functions/README.md"), {"functions", "deploy"})

    def test_vapid_generator_runs_the_functions_job_only(self):
        # Spec 010, T096: the functions job checks tools/web_push; nothing to deploy.
        self.assertEqual(self.areas("tools/web_push/generate_vapid_keys.ts"), {"functions"})
        self.assertEqual(self.areas("tools/web_push/deno.lock"), {"functions"})

    def test_negocios_web_runs_for_the_panel_and_its_checks(self):
        # Spec 010, T101: the site, the packages, the CSP check and wrangler.
        self.assertEqual(self.areas("apps/negocios/web/_headers"), {"flutter", "negocios_web"})
        self.assertEqual(self.areas("apps/negocios/lib/main_stg.dart"), {"flutter", "negocios_web"})
        self.assertEqual(self.areas("packages/horelia_ui/lib/a.dart"), {"flutter", "android", "negocios_web"})
        self.assertEqual(self.areas("tools/quality/check_negocios_csp.sh"), {"flutter", "negocios_web"})
        self.assertEqual(self.areas("tools/quality/push_sw_test.mjs"), {"flutter", "negocios_web"})
        self.assertEqual(self.areas("tools/quality/turnstile_page_test.mjs"), {"flutter", "negocios_web"})
        self.assertEqual(self.areas("tools/ci/negocios_headers.sh"), {"negocios_web"})
        self.assertEqual(self.areas("tools/ci/wrangler/package-lock.json"), {"negocios_web"})

    def test_negocios_web_skips_tests_and_the_client_app(self):
        self.assertEqual(self.areas("apps/negocios/test/a_test.dart"), {"flutter"})
        self.assertEqual(self.areas("apps/negocios/integration_test/e_test.dart"), {"flutter"})
        self.assertNotIn("negocios_web", self.areas("apps/cliente/lib/main.dart"))
        self.assertNotIn("negocios_web", self.areas("apps/negocios/README.md"))

    def test_app_tests_skip_the_apk(self):
        self.assertEqual(self.areas("apps/cliente/test/a_test.dart"), {"flutter"})
        self.assertEqual(self.areas("apps/cliente/lib/main.dart"), {"flutter", "android"})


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

    def test_negocios_web_without_cloudflare_counts(self):
        # Spec 010, T101: green with the warning proves the area (no runner on
        # every push while Cloudflare is not configured); a failure does not.
        jobs = changes.job_conclusions({"jobs": [
            {"name": "checks / changes", "conclusion": "success", "steps": []},
            {"name": "negocios-web", "conclusion": "success",
             "steps": [{"name": "Publish to Cloudflare Pages", "conclusion": "skipped"}]},
        ]})
        self.assertTrue(changes.proven("negocios_web", jobs, "success"))
        self.assertFalse(changes.proven("negocios_web", dict(jobs, **{"negocios-web": "failure"}), "failure"))

    def test_negocios_web_skipped_after_failed_checks_does_not_prove(self):
        jobs = dict(ALL_OK, **{"checks / flutter": "failure", "negocios-web": "skipped"})
        self.assertFalse(changes.proven("negocios_web", jobs, "failure"))
        self.assertTrue(changes.proven("negocios_web", dict(ALL_OK, **{"negocios-web": "skipped"}), "failure"))

    def test_missing_job_does_not_prove(self):
        self.assertFalse(changes.proven("deploy", {"checks / changes": "success"}, "success"))


class StepProofTest(unittest.TestCase):
    """Finding 6: a green migrations or deploy job without the staging credentials
    applied nothing, so it is no proof."""

    def job(self, name, step, step_conclusion):
        return {"name": name, "conclusion": "success", "steps": [{"name": step, "conclusion": step_conclusion}]}

    def test_missing_credentials_are_no_proof(self):
        jobs = changes.job_conclusions({"jobs": [
            self.job("migrations", "Push the migrations", "skipped"),
            self.job("functions-deploy", "Deploy the functions", "skipped"),
            {"name": "checks / changes", "conclusion": "success", "steps": []},
        ]})
        self.assertEqual(jobs["migrations"], "no-op")
        self.assertFalse(changes.proven("migrations", jobs, "success"))
        self.assertFalse(changes.proven("deploy", jobs, "success"))

    def test_applied_is_proof(self):
        jobs = changes.job_conclusions({"jobs": [self.job("migrations", "Push the migrations", "success")]})
        self.assertTrue(changes.proven("migrations", jobs, "success"))


def run_git(repo, *args):
    """Runs git in repo and returns the new HEAD (empty before the first commit)."""
    subprocess.run(["git", "-C", str(repo), "-c", "commit.gpgsign=false", *args],
                   check=True, capture_output=True, text=True)
    head = subprocess.run(["git", "-C", str(repo), "rev-parse", "--verify", "-q", "HEAD"],
                          capture_output=True, text=True, check=False)
    return head.stdout.strip()


MINI_FILTERS = """
flutter:
  - 'apps/**'
supabase:
  - 'supabase/**'
android:
  - 'apps/**'
migrations:
  - 'supabase/migrations/**'
functions:
  - 'supabase/functions/**'
deploy:
  - 'supabase/functions/**'
negocios_web:
  - 'apps/negocios/**'
"""

ALL_PASSED = {
    "checks / changes": "success", "checks / gitleaks": "success", "checks / flutter": "success",
    "checks / supabase": "success", "checks / functions": "success", "commits": "success",
    "android": "success", "migrations": "success", "functions-deploy": "success",
    "negocios-web": "success",
}


class DecisionTest(unittest.TestCase):
    """main_bases(), decide() and main() against a temporary repository and fake runs."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.repo = Path(self.tmp.name, "repo")
        self.fixture = Path(self.tmp.name, "runs")
        (self.fixture / "jobs").mkdir(parents=True)
        self.repo.mkdir()
        run_git(self.repo, "init", "-q", "-b", "main")
        run_git(self.repo, "config", "user.email", "t@example.com")
        run_git(self.repo, "config", "user.name", "t")
        self.runs = []
        self.commit("README.md")

    def commit(self, *files):
        for name in files:
            path = self.repo / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(path.read_text() + "x" if path.exists() else "x")
        run_git(self.repo, "add", "-A")
        return run_git(self.repo, "commit", "-q", "-m", "c")

    def add_run(self, sha, jobs, conclusion="failure"):
        run_id = len(self.runs) + 1
        self.runs.append({"id": run_id, "status": "completed", "conclusion": conclusion, "head_branch": "main",
                          "head_sha": sha, "created_at": f"2026-12-02T10:{run_id:02d}:00Z"})
        steps = {"migrations": "Push the migrations", "functions-deploy": "Deploy the functions"}
        payload = [{"name": n, "conclusion": c,
                    "steps": [{"name": steps[n], "conclusion": c}] if n in steps else []}
                   for n, c in jobs.items()]
        (self.fixture / "jobs" / f"{run_id}.json").write_text(json.dumps({"jobs": payload}))
        (self.fixture / "runs.json").write_text(json.dumps({"workflow_runs": self.runs}))

    def decide(self, head, event="push", fixture=True, filters=MINI_FILTERS):
        env = {"FILTERS": filters, "EVENT": event, "REF": "refs/heads/main", "HEAD_SHA": head,
               "RUN_ID": "999", "REPO": "o/r", "GITHUB_OUTPUT": ""}
        if fixture:
            env["CI_RUNS_FIXTURE"] = str(self.fixture)
        cwd = os.getcwd()
        os.chdir(self.repo)
        try:
            with mock.patch.dict(os.environ, env, clear=False), \
                    redirect_stdout(io.StringIO()) as out, redirect_stderr(io.StringIO()):
                os.environ.pop("CI_CUTOFF", None)
                if not fixture:
                    os.environ.pop("CI_RUNS_FIXTURE", None)
                changes.main()
        finally:
            os.chdir(cwd)
        return {k for k, v in (line.split("=") for line in out.getvalue().split()) if v == "true"}

    def test_docs_only_push_after_a_failed_deploy_runs_nothing_else(self):
        base = self.commit("apps/a.dart", "supabase/functions/f.ts")
        self.add_run(base, dict(ALL_PASSED, **{"functions-deploy": "failure", "commits": "failure"}))
        head = self.commit("docs/x.md")
        # The deploy has no proof: it runs again (and brings the deno checks).
        self.assertEqual(self.decide(head), {"deploy", "functions"})

    def test_failed_negocios_publication_runs_again(self):
        base = self.commit("apps/negocios/web/_headers")
        self.add_run(base, dict(ALL_PASSED, **{"negocios-web": "failure"}))
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), {"negocios_web"})

    def test_client_app_change_does_not_publish_the_panel(self):
        base = self.commit("apps/negocios/web/_headers")
        self.add_run(base, ALL_PASSED, "success")
        head = self.commit("apps/cliente/lib/a.dart")
        self.assertEqual(self.decide(head), {"flutter", "android"})

    def test_dropped_run_is_covered_by_the_next(self):
        base = self.commit("apps/a.dart")
        self.add_run(base, ALL_PASSED, "success")
        self.commit("supabase/migrations/1.sql")  # its run was dropped from the queue
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), {"migrations", "supabase"})

    def test_pending_migrations_force_the_supabase_checks(self):
        base = self.commit("supabase/migrations/1.sql")
        # supabase passed at the head, migrations failed: only migrations is pending.
        self.add_run(base, dict(ALL_PASSED, migrations="failure"))
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), {"migrations", "supabase"})

    def test_pending_deploy_forces_the_deno_checks(self):
        base = self.commit("supabase/functions/f.ts")
        self.add_run(base, dict(ALL_PASSED, **{"functions-deploy": "failure"}))
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), {"deploy", "functions"})

    def test_cancelled_run_proves_only_what_passed(self):
        base = self.commit("apps/a.dart")
        self.add_run(base, ALL_PASSED, "success")
        mid = self.commit("apps/b.dart")
        self.add_run(mid, dict(ALL_PASSED, **{"checks / flutter": "success", "android": "skipped",
                                              "migrations": "skipped", "functions-deploy": "skipped"}),
                     "cancelled")
        head = self.commit("docs/x.md")
        # flutter passed at mid; android was never decided there, so it compares with base.
        self.assertEqual(self.decide(head), {"android"})

    def test_run_of_a_newer_commit_is_not_a_base(self):
        old = self.commit("apps/a.dart")
        self.add_run(old, ALL_PASSED, "success")
        head = self.commit("apps/b.dart")
        run_git(self.repo, "checkout", "-q", "-b", "later")
        newer = self.commit("supabase/functions/f.ts")
        self.add_run(newer, ALL_PASSED, "success")
        run_git(self.repo, "checkout", "-q", "main")
        # Re-run of head: the newer run is ignored as a base, and the deploy is
        # never sent over the newer one.
        self.assertEqual(self.decide(head), {"flutter", "android"})

    def test_newer_deploy_blocks_an_older_one(self):
        old = self.commit("supabase/functions/f.ts")
        self.add_run(old, dict(ALL_PASSED, **{"functions-deploy": "failure"}))
        head = self.commit("supabase/functions/g.ts")
        run_git(self.repo, "checkout", "-q", "-b", "later")
        newer = self.commit("docs/y.md")
        self.add_run(newer, ALL_PASSED, "success")
        run_git(self.repo, "checkout", "-q", "main")
        self.assertNotIn("deploy", self.decide(head))

    def test_no_proof_within_the_limit_runs_the_area(self):
        base = self.commit("apps/a.dart")
        self.add_run(base, ALL_PASSED, "success")
        for _ in range(changes.MAX_RUNS):
            sha = self.commit("docs/x.md")
            self.add_run(sha, dict(ALL_PASSED, android="failure"))
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), {"android"})

    def test_api_failure_runs_everything(self):
        head = self.commit("docs/x.md")
        with mock.patch.object(changes, "gh_json", side_effect=RuntimeError("down")):
            self.assertEqual(self.decide(head, fixture=False), set(changes.PROOF_JOBS))

    def test_malformed_reply_runs_everything(self):
        base = self.commit("apps/a.dart")
        self.add_run(base, ALL_PASSED, "success")
        (self.fixture / "jobs" / "1.json").write_text(json.dumps({"jobs": None}))
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head), set(changes.PROOF_JOBS))

    def test_broken_filters_run_everything(self):
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head, filters="flutter:\n  - 'apps/**'\n"), set(changes.PROOF_JOBS))

    def test_manual_dispatch_runs_everything(self):
        head = self.commit("docs/x.md")
        self.assertEqual(self.decide(head, event="workflow_dispatch"), set(changes.PROOF_JOBS))

    def test_pull_request_uses_its_own_files(self):
        self.commit("supabase/migrations/1.sql")
        run_git(self.repo, "checkout", "-q", "-b", "feature")
        self.commit("apps/a.dart")
        run_git(self.repo, "checkout", "-q", "main")
        self.commit("supabase/functions/f.ts")  # main moved on meanwhile
        head = run_git(self.repo, "merge", "-q", "--no-ff", "feature", "-m", "merge")
        self.assertEqual(self.decide(head, event="pull_request"), {"flutter", "android"})


if __name__ == "__main__":
    unittest.main()
