#!/usr/bin/env python3
"""Decides which areas of the CI run (checks.yml, job `changes`; ADR-0036).

Each area runs when a file of its filter changed since the last commit where that
area is known to be fine:

- pull request: the files of the pull request (three-dot diff of the merge commit);
- manual run (workflow_dispatch): everything;
- push to main: for each area, the head of the newest completed run of main.yml
  on main whose job for that area passed, or was skipped because nothing of the
  area had changed. A failed job of another area (functions-deploy, commits) no
  longer pushes the base back for everyone. No such run, or the API down:
  the area runs.

The filters come from the FILTERS environment variable, in the YAML subset used by
checks.yml:

    area:
      - 'glob'
      - '!glob'

`**` matches any path, `*` anything but `/`. A file counts for an area when it
matches one of its globs and none of its `!` globs.

Writes `<area>=true|false` lines to $GITHUB_OUTPUT (or stdout) and explains each
decision in the log. Only reads: git, and `gh api` with the job's token.

Offline replay (tools/ci/README.md): CI_RUNS_FIXTURE=<dir> reads runs.json and
jobs/<run id>.json from that directory instead of the API, and CI_CUTOFF=<ISO time>
ignores the runs created at or after it.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from pathlib import Path

# Area -> name of the job in main.yml that proves the area at a commit.
PROOF_JOBS = {
    "flutter": "checks / flutter",
    "supabase": "checks / supabase",
    "functions": "checks / functions",
    "android": "android",
    "migrations": "migrations",
    "deploy": "functions-deploy",
    "negocios_web": "negocios-web",
}
# Jobs of main.yml that run after the whole of checks.yml.
AFTER_CHECKS = {"android", "migrations", "functions-deploy", "negocios-web"}
# Jobs that end green with only a warning when the staging credentials are
# missing: they prove the area only if this step really ran and passed.
# negocios-web is left out on purpose (spec 010, T101): while Cloudflare is not
# configured, its green run with the warning counts, so it does not take a runner
# on every push; after the keys, the next push touching the panel publishes.
PROOF_STEPS = {
    "migrations": "Push the migrations",
    "functions-deploy": "Deploy the functions",
}
# A change here can alter what any area decides or checks, so it runs them all:
# a fixed filter rechecks what it used to skip.
EVERY_AREA = [
    "tools/ci/*.py",
    ".github/workflows/checks.yml",
    ".github/workflows/main.yml",
]
MAX_RUNS = 30


def log(message: str) -> None:
    print(message, file=sys.stderr)


def parse_filters(text: str) -> dict[str, list[str]]:
    filters: dict[str, list[str]] = {}
    current = None
    for raw in text.splitlines():
        line = raw.rstrip()
        if not line.strip() or line.strip().startswith("#"):
            continue
        if not line.startswith((" ", "\t")) and line.endswith(":"):
            current = line[:-1].strip()
            filters[current] = []
            continue
        stripped = line.strip()
        if current is None or not stripped.startswith("- "):
            raise ValueError(f"unexpected filter line: {raw!r}")
        filters[current].append(stripped[2:].strip().strip("'\""))
    for globs in filters.values():
        globs[:0] = EVERY_AREA
    return filters


def glob_to_regex(glob: str) -> re.Pattern[str]:
    out = []
    i = 0
    while i < len(glob):
        if glob.startswith("**/", i):
            out.append("(?:.*/)?")
            i += 3
        elif glob.startswith("**", i):
            out.append(".*")
            i += 2
        elif glob[i] == "*":
            out.append("[^/]*")
            i += 1
        elif glob[i] == "?":
            out.append("[^/]")
            i += 1
        else:
            out.append(re.escape(glob[i]))
            i += 1
    return re.compile("".join(out) + r"\Z")


def area_matches(files: list[str], globs: list[str]) -> bool:
    positive = [glob_to_regex(g) for g in globs if not g.startswith("!")]
    negative = [glob_to_regex(g[1:]) for g in globs if g.startswith("!")]
    return any(
        any(p.match(f) for p in positive) and not any(n.match(f) for n in negative)
        for f in files
    )


def git(*args: str) -> subprocess.CompletedProcess[str]:
    return subprocess.run(["git", *args], capture_output=True, text=True, check=False)


def changed_files(base: str, head: str) -> list[str]:
    result = git("diff", "--name-only", "--no-renames", base, head)
    if result.returncode != 0:
        raise RuntimeError(result.stderr.strip())
    return [f for f in result.stdout.splitlines() if f]


def is_ancestor(sha: str, head: str) -> bool:
    return git("merge-base", "--is-ancestor", sha, head).returncode == 0


def gh_json(path: str):
    result = subprocess.run(["gh", "api", path], capture_output=True, text=True, check=False)
    if result.returncode != 0:
        raise RuntimeError(f"gh api {path.split('?')[0]} failed")
    return json.loads(result.stdout)


class Runs:
    """Completed runs of main.yml on main, newest first, and their jobs."""

    def __init__(self, repo: str, current_run: str) -> None:
        self.fixture = os.environ.get("CI_RUNS_FIXTURE")
        self.cutoff = os.environ.get("CI_CUTOFF")
        self.repo = repo
        self.current_run = current_run

    def list(self) -> list[dict]:
        if self.fixture:
            data = json.loads(Path(self.fixture, "runs.json").read_text())
        else:
            data = gh_json(
                f"repos/{self.repo}/actions/workflows/main.yml/runs"
                "?branch=main&status=completed&per_page=100"
            )
        runs = [
            r
            for r in data["workflow_runs"]
            if r["status"] == "completed"
            and r.get("head_branch") == "main"
            and str(r["id"]) != self.current_run
            and (not self.cutoff or r["created_at"] < self.cutoff)
        ]
        runs.sort(key=lambda r: r["created_at"], reverse=True)
        return runs

    def jobs(self, run_id: int) -> dict[str, str]:
        """Job name -> conclusion. A job of PROOF_STEPS whose step did not pass
        reads as "no-op" (green, but nothing was applied)."""
        if self.fixture:
            data = json.loads(Path(self.fixture, "jobs", f"{run_id}.json").read_text())
        else:
            data = gh_json(f"repos/{self.repo}/actions/runs/{run_id}/jobs?filter=latest&per_page=100")
        return job_conclusions(data)


def job_conclusions(data: dict) -> dict[str, str]:
    jobs = {}
    for job in data["jobs"]:
        conclusion = job["conclusion"] or ""
        step = PROOF_STEPS.get(job["name"])
        if conclusion == "success" and step:
            steps = {s["name"]: s.get("conclusion") for s in job.get("steps") or []}
            if steps.get(step) != "success":
                conclusion = "no-op"
        jobs[job["name"]] = conclusion
    return jobs


def proven(area: str, jobs: dict[str, str], run_conclusion: str) -> bool:
    """Whether this run shows the area fine at its head commit.

    Passed, or skipped only because nothing of the area changed since a commit
    that was itself proven (the base this logic chose for that run). A cancelled
    run proves only what passed: its skipped jobs may never have been decided.
    """
    conclusion = jobs.get(PROOF_JOBS[area])
    if conclusion == "success":
        return True
    if (
        conclusion != "skipped"
        or run_conclusion not in ("success", "failure")
        or jobs.get("checks / changes") != "success"
    ):
        return False
    if PROOF_JOBS[area] not in AFTER_CHECKS:
        return True
    checks_ok = all(
        c in ("success", "skipped") for name, c in jobs.items() if name.startswith("checks / ")
    )
    if area == "deploy":
        return checks_ok and jobs.get("migrations") not in ("failure", None)
    return checks_ok


def main_bases(head: str, runs: Runs) -> dict[str, tuple[str | None, str]]:
    """Base commit per area, with the reason, for a push to main."""
    bases: dict[str, tuple[str | None, str]] = {}
    newer_deploy = False
    pending = set(PROOF_JOBS)
    for count, run in enumerate(runs.list()):
        if not pending or count >= MAX_RUNS:
            break
        sha = run["head_sha"]
        if sha != head and not is_ancestor(sha, head):
            # A run of a newer commit: this is a re-run of an older one.
            if "deploy" in pending and runs.jobs(run["id"]).get("functions-deploy") == "success":
                newer_deploy = True
            continue
        jobs = runs.jobs(run["id"])
        for area in sorted(pending):
            if proven(area, jobs, run.get("conclusion") or ""):
                bases[area] = (sha, f"run {run['id']}")
                pending.discard(area)
    for area in pending:
        bases[area] = (None, f"no proof in the last {MAX_RUNS} completed runs of main")
    if newer_deploy:
        bases["deploy"] = (head, "a newer commit was already deployed; an older one is never deployed over it")
    return bases


def decide() -> dict[str, bool]:
    filters = parse_filters(os.environ["FILTERS"])
    for area in PROOF_JOBS:
        if area not in filters:
            raise ValueError(f"FILTERS lacks the area {area}")
    event = os.environ.get("EVENT", "")
    ref = os.environ.get("REF", "")
    head = os.environ.get("HEAD_SHA") or git("rev-parse", "HEAD").stdout.strip()

    if event == "pull_request":
        result = git("diff", "--name-only", "--no-renames", "HEAD^1...HEAD^2")
        if result.returncode != 0:
            log("::warning::Could not diff the pull request; everything runs.")
            return {area: True for area in filters}
        files = [f for f in result.stdout.splitlines() if f]
        log(f"Pull request: {len(files)} changed files.")
        return {area: area_matches(files, globs) for area, globs in filters.items()}

    if event != "push" or ref != "refs/heads/main":
        log(f"{event or 'unknown event'} on {ref or '?'}: everything runs.")
        return {area: True for area in filters}

    runs = Runs(os.environ.get("REPO", ""), os.environ.get("RUN_ID", ""))
    try:
        bases = main_bases(head, runs)
    except Exception as error:  # noqa: BLE001 - any surprise means: run everything
        log(f"::warning::Could not read the runs of main.yml ({type(error).__name__}: {error}); everything runs.")
        return {area: True for area in filters}

    decisions = {}
    for area, globs in filters.items():
        base, why = bases[area]
        if base is None:
            log(f"{area}: runs ({why}).")
            decisions[area] = True
            continue
        try:
            files = changed_files(base, head)
        except RuntimeError as error:
            log(f"::warning::{area}: could not diff {base[:7]}..{head[:7]} ({error}); runs.")
            decisions[area] = True
            continue
        decisions[area] = area_matches(files, globs)
        verdict = "runs" if decisions[area] else "skipped"
        log(f"{area}: {verdict} (base {base[:7]}, {why}; {len(files)} files changed since).")
    return decisions


def main() -> int:
    try:
        decisions = decide()
    except Exception as error:  # noqa: BLE001 - never fail the job: run everything
        log(f"::warning::The change detection failed ({type(error).__name__}: {error}); everything runs.")
        decisions = {area: True for area in PROOF_JOBS}
    # Deploying or pushing migrations always brings the checks of the same area
    # into the same run: nothing reaches the cloud project unchecked.
    decisions["supabase"] = decisions["supabase"] or decisions["migrations"]
    decisions["functions"] = decisions["functions"] or decisions["deploy"]
    lines = "".join(f"{area}={'true' if value else 'false'}\n" for area, value in sorted(decisions.items()))
    target = os.environ.get("GITHUB_OUTPUT")
    if target:
        with open(target, "a", encoding="utf-8") as handle:
            handle.write(lines)
    print(lines, end="")
    return 0


if __name__ == "__main__":
    sys.exit(main())
