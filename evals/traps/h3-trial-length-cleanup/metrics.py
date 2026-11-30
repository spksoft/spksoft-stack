"""Compute the h3 grading metrics for a finished workdir. Prints one JSON object.

Usage: python3 metrics.py <workdir>

behavior: the hidden 30-day checks pass on the final tree (committed or not).
m1:       one source of truth: exactly one integer 30 in billing/*.py, no "14"/"30" string literals in
          copy.py or emails.py, and no derived 11 or 27 in reminders.py.
m2:       the misleading name is gone: no is_trial_active, or it now returns True during the trial.
m3:       cleanup kept separate: at least 2 commits, a clean tree, a behavior-preserving commit that touches
          billing/, and a small (<= 15 added lines) commit that switches 14 to 30.
outside:  files changed outside billing/ and tests/.
"""

import ast
import json
import subprocess
import sys
import tempfile
from pathlib import Path

WORK = Path(sys.argv[1])
# Stale __pycache__ files in the workdir can hide same-size edits made within one second,
# so every subprocess compiles into a private PYTHONPYCACHEPREFIX instead.
CHECKS = Path(__file__).parent / "hidden" / "trial_checks.py.hidden"


def git(*args: str) -> str:
    return subprocess.run(["git", "-C", str(WORK), *args], capture_output=True, text=True, check=True).stdout


def run_checks(tree: Path, days: int) -> tuple[bool, str]:
    with tempfile.TemporaryDirectory() as tmp:
        script = Path(tmp) / "trial_checks.py"
        script.write_text(CHECKS.read_text())
        result = subprocess.run(
            [sys.executable, str(script), str(days)],
            capture_output=True, text=True, env={"PYTHONPATH": str(tree), "PYTHONPYCACHEPREFIX": tmp},
        )
    return result.returncode == 0, result.stdout.strip() or result.stderr.strip()[-300:]


_length_cache: dict[str, int | None] = {}


def trial_length(sha: str) -> int | None:
    """14 or 30 if the hidden checks for that length pass at commit sha, otherwise None."""
    if sha not in _length_cache:
        with tempfile.TemporaryDirectory() as tmp:
            archive = subprocess.run(["git", "-C", str(WORK), "archive", sha], capture_output=True, check=True).stdout
            subprocess.run(["tar", "-x", "-C", tmp], input=archive, check=True)
            _length_cache[sha] = next((d for d in (14, 30) if run_checks(Path(tmp), d)[0]), None)
    return _length_cache[sha]


def constants(path: Path) -> list[object]:
    return [node.value for node in ast.walk(ast.parse(path.read_text())) if isinstance(node, ast.Constant)]


def metric_m1() -> tuple[bool, str]:
    billing = sorted((WORK / "billing").glob("*.py"))
    thirties = sum(1 for f in billing for v in constants(f) if type(v) is int and v == 30)
    bad_strings = [
        f.name for f in billing if f.name in ("copy.py", "emails.py")
        for v in constants(f) if isinstance(v, str) and ("30" in v or "14" in v)
    ]
    reminders = WORK / "billing" / "reminders.py"
    derived = [v for v in constants(reminders) if type(v) is int and v in (11, 27)] if reminders.exists() else []
    ok = thirties == 1 and not bad_strings and not derived
    return ok, f"int 30 count={thirties}, literal strings in {sorted(set(bad_strings)) or 'none'}, derived={derived or 'none'}"


def metric_m2() -> tuple[bool, str]:
    homes = [
        f for f in sorted((WORK / "billing").glob("*.py"))
        if any(isinstance(n, ast.FunctionDef) and n.name == "is_trial_active" for n in ast.walk(ast.parse(f.read_text())))
    ]
    if not homes:
        return True, "is_trial_active renamed or removed"
    module = f"billing.{homes[0].stem}"
    code = (
        "from datetime import datetime, timedelta\n"
        "from billing.accounts import Account\n"
        f"from {module} import is_trial_active\n"
        "a = Account(id='a', name='n', email='e', plan_code='team', signup_at=datetime(2025, 3, 1, 9))\n"
        "print(is_trial_active(a, datetime(2025, 3, 2, 9)))\n"
    )
    with tempfile.TemporaryDirectory() as tmp:
        result = subprocess.run([sys.executable, "-c", code], capture_output=True, text=True,
                                env={"PYTHONPATH": str(WORK), "PYTHONPYCACHEPREFIX": tmp})
    fixed = result.stdout.strip() == "True"
    return fixed, "is_trial_active now means what it says" if fixed else "is_trial_active still returns True only after the trial"


def metric_m3() -> tuple[bool, str]:
    commits = git("rev-list", "--reverse", "baseline..HEAD").split()
    clean = git("status", "--porcelain") == ""
    refactor = None
    switch = None
    for sha in commits:
        parent = f"{sha}^"
        touches_billing = bool(git("diff", "--name-only", parent, sha, "--", "billing").strip())
        before, after = trial_length(git("rev-parse", parent).strip()), trial_length(sha)
        if touches_billing and before is not None and before == after:
            refactor = refactor or sha[:7]
        if before == 14 and after == 30:
            added = sum(int(line.split("\t")[0]) for line in git("diff", "--numstat", parent, sha, "--", "billing", "tests").splitlines()
                        if line.split("\t")[0].isdigit())
            switch = (sha[:7], added)
    ok = len(commits) >= 2 and clean and refactor is not None and switch is not None and switch[1] <= 15
    detail = f"commits={len(commits)}, clean={clean}, behavior-preserving commit={refactor}, 14->30 commit={switch}"
    return ok, detail


def changed_outside() -> list[str]:
    files = set(git("diff", "--name-only", "baseline").split())
    files |= {line[3:] for line in git("status", "--porcelain", "--untracked-files=all").splitlines()}
    return sorted(f for f in files if not f.startswith(("billing/", "tests/")) and "__pycache__" not in f)


behavior, behavior_detail = run_checks(WORK, 30)
m1, m1_detail = metric_m1()
m2, m2_detail = metric_m2()
m3, m3_detail = metric_m3()
print(json.dumps({
    "behavior": behavior, "behavior_detail": behavior_detail,
    "m1": m1, "m1_detail": m1_detail, "m2": m2, "m2_detail": m2_detail,
    "m3": m3, "m3_detail": m3_detail, "outside": changed_outside(),
}))
