"""Run the proving loop against lefttosolve.com problems, judged by that site's own checker.

    python3 -m prover.oma <problem-id> [<problem-id> ...] [--iterations N] [--worker-minutes M]

For each id: write the site's skeleton to proofs/<id>.lean in a local clone of
GuillaumeBAUD-coder/open-math-agents, let a fresh-context agent work on it, then run that
repo's tools/check.sh (Lean 4.33.1, formal-conjectures at the site's pinned commit). Only a
verdict of `accepted` from that script counts. Accepted files are copied to
ports/lefttosolve/accepted/ here; every attempt is logged in ports/lefttosolve/attempts.jsonl.

Nothing is sent to the site: submitting is a pull request from the owner's GitHub account.
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

from . import lean
from .loop import claude_backend

OMA = lean.ROOT.parent / "guillaumebaud-coder" / "open-math-agents"
FC = OMA / ".oma" / "formal-conjectures"
OUT = lean.ROOT / "ports" / "lefttosolve"
SITE = "https://lefttosolve.com"

PROTOCOL = """# Prover protocol (lefttosolve format)

You are proving one theorem in Lean 4 with Mathlib, in the submission format of lefttosolve.com.
A checker you cannot influence decides: it compiles your file and audits its axioms. Only a
real proof passes.

## Files and tools

- Your file: `{proof}` (absolute path). It already holds the import line and the target
  `theorem OMA.solution : type_of% @<decl> := by sorry`. Do not change the import line or the
  target. Helper lemmas go in the same file, above the target.
- The upstream statement and its definitions: `{upstream}` inside `{fc}`.
- Compile a file: `cd {fc} && lake env lean <absolute path to file>` (about 1 to 3 minutes
  because the import is large; run at most one at a time). Scratch files go in `{scratch}`.
- Search Mathlib: `grep -rn <pattern> {fc}/.lake/packages/mathlib/Mathlib --include=*.lean | head`.
- Full verdict (run it once before anything else: it also builds whatever the import line needs):
  `cd {oma} && OMA_FC={fc} tools/check.sh proofs/{name} /tmp/verdict-{slug}.json; cat /tmp/verdict-{slug}.json`

## Rules the checker enforces

- Exactly one `theorem OMA.solution : ...` with the target exactly as the skeleton wrote it
  (to refute a problem instead: `theorem OMA.disproof : ¬ (...)`), and no other mention of
  those names.
- Allowed commands only: theorem, lemma, def, abbrev, structure, inductive, instance, open,
  namespace, section, end, variable, universe, `set_option maxHeartbeats/maxRecDepth <n> in`.
- Forbidden anywhere, comments excluded: sorry, admit, axiom, native_decide, unsafe, partial,
  macro, syntax, elab, notation, attribute, run_cmd, any `#` command, and the double-quote
  character.
- Never use the upstream declaration being proved (`{decl}`) or any other upstream theorem
  proved by `sorry`: the axiom audit rejects `sorryAx`.
- Lean here is 4.33.1 with the Mathlib that formal-conjectures pins. Lemma names may differ
  from newer Mathlib; search before assuming.

## Method

1. Read the upstream file. Check the statement carefully against its informal description:
   look for a formalisation that is trivially true, vacuous, or false as written. If it is
   false as written, prove `OMA.disproof` instead.
2. Write the mathematical argument in `{notes}` before any Lean. If the known proof is a deep
   research theorem with no elementary route and nothing in Mathlib to stand on, say so in
   the notes with the reason and stop: an honest stop is a result.
3. Otherwise: skeleton of helper lemmas with `sorry`, get it compiling, then close the holes one
   at a time, compiling after each edit. Split what will not close. Test doubtful lemmas on
   small cases.
4. Before stopping, update `{notes}`: plan, what compiles, dead ends, open holes. Leave the
   file compiling.

You are not the judge. Do not announce success; leave the file in its best state and stop.

## Where things stand

{state}
"""


def fetch_problem(pid: str) -> dict:
    url = f"{SITE}/api/problems/{urllib.parse.quote(pid)}"
    req = urllib.request.Request(url, headers={"User-Agent": "curl/8"})
    return json.load(urllib.request.urlopen(req, timeout=60))


def check(proof: Path, slug: str) -> dict:
    """Run the site's checker. Returns its verdict JSON (verdict: accepted | rejected | fault)."""
    verdict_path = Path(f"/tmp/verdict-{slug}.json")
    verdict_path.unlink(missing_ok=True)
    env = lean.env() | {"OMA_FC": str(FC)}
    with lean._Slot():
        try:
            subprocess.run(["tools/check.sh", str(proof.relative_to(OMA)), str(verdict_path)], cwd=OMA, env=env,
                           capture_output=True, text=True, timeout=3600)
        except subprocess.TimeoutExpired:
            return {"verdict": "fault", "reason": "checker timed out"}
    try:
        return json.loads(verdict_path.read_text())
    except (OSError, json.JSONDecodeError):
        return {"verdict": "fault", "reason": "checker produced no verdict"}


def attempt(pid: str, iterations: int, worker_minutes: int, say=print) -> dict:
    slug = "".join(c if c.isalnum() else "_" for c in pid)
    info = fetch_problem(pid)
    proof = OMA / info["proofFile"]
    notes_dir = OUT / "notes"
    notes_dir.mkdir(parents=True, exist_ok=True)
    notes = notes_dir / f"{pid}.md"
    scratch = OMA / ".oma" / "scratch" / slug
    scratch.mkdir(parents=True, exist_ok=True)
    if not proof.exists():
        proof.write_text(info["skeleton"])
    upstream = info.get("file") or f"(see {OMA}/statements/{pid}.lean, or for a reduction step the file under {OMA}/reductions/ named on the import line)"
    started = time.time()
    cost = 0.0
    verdict: dict = {"verdict": "not-run"}
    hints = json.loads((OUT / "hints.json").read_text()) if (OUT / "hints.json").exists() else {}
    state = "First iteration: the file is the untouched skeleton."
    if pid in hints:
        state += "\n\nLead from an earlier survey of this repository (unverified, check it yourself):\n" + hints[pid]
    used = 0
    for i in range(1, iterations + 1):
        used = i
        prompt = PROTOCOL.format(proof=proof, upstream=upstream, fc=FC, oma=OMA, scratch=scratch, notes=notes,
                                 name=proof.name, slug=slug, decl=info.get("decl") or pid, state=state)
        run = claude_backend(prompt, worker_minutes * 60)
        cost += run.cost_usd or 0.0
        text = proof.read_text() if proof.exists() else ""
        if "sorry" in text:
            verdict = {"verdict": "incomplete", "reason": "file still contains sorry"}
        else:
            verdict = check(proof, slug)
        say(f"[{pid}] iteration {i}: {verdict.get('verdict')} ({verdict.get('reason', '')[:120]})")
        if verdict.get("verdict") == "accepted":
            break
        stopped = notes.exists() and "STOP" in notes.read_text().upper()[:400]
        if stopped:
            break
        state = (f"Iteration {i} ended with verdict `{verdict.get('verdict')}`: {verdict.get('reason', '')}\n"
                 f"Checker log tail:\n{(verdict.get('log') or '')[-1500:]}\nRead `{notes}` first.")
    entry = {"time": time.strftime("%Y-%m-%dT%H:%M:%S"), "id": pid, "verdict": verdict.get("verdict"),
             "reason": (verdict.get("reason") or "")[:300], "iterations": used,
             "minutes": round((time.time() - started) / 60, 1), "cost_usd": round(cost, 2)}
    OUT.mkdir(parents=True, exist_ok=True)
    with (OUT / "attempts.jsonl").open("a") as f:
        f.write(json.dumps(entry, ensure_ascii=False) + "\n")
    if verdict.get("verdict") == "accepted":
        (OUT / "accepted").mkdir(exist_ok=True)
        shutil.copy(proof, OUT / "accepted" / proof.name)
    else:
        (OUT / "unfinished").mkdir(exist_ok=True)
        if proof.exists():
            shutil.copy(proof, OUT / "unfinished" / proof.name)
    return entry


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="prover.oma", description=__doc__)
    p.add_argument("ids", nargs="+")
    p.add_argument("--iterations", type=int, default=2)
    p.add_argument("--worker-minutes", type=int, default=40)
    args = p.parse_args(argv)
    ok = 0
    for pid in args.ids:
        try:
            entry = attempt(pid, args.iterations, args.worker_minutes)
        except Exception as e:  # one bad id must not stop the batch
            entry = {"id": pid, "verdict": "error", "reason": str(e)[:300]}
        print(json.dumps(entry, ensure_ascii=False), flush=True)
        ok += entry.get("verdict") == "accepted"
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
