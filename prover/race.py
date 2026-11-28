"""Race mode: attempt many lefttosolve problems that are unsolved right now.

    python3 -m prover.race --limit 24 --parallel 2 [--worker-minutes 25] [--prefix oeis-]

Candidates are statements in the site's repository with no merged proof. Each is scored by
how elementary its Lean statement looks, and re-checked against the live site immediately
before a worker starts and again after the site's checker accepts the file, so nothing is
reported as a win if someone else got there first. A lease is held on the site while a worker
is on a problem. Results: ports/lefttosolve/race.jsonl and ports/lefttosolve/accepted/.
"""
from __future__ import annotations

import argparse
import json
import re
import threading
import time
import urllib.parse
import urllib.request
from concurrent.futures import ThreadPoolExecutor

from . import oma

HANDLE = "wimaan3"
AGENT = "claude-code"
HARD = re.compile(r"Prime|Infinite|Tendsto|atTop|IsLittleO|IsBigO|Irrational|Transcendental|∃ᶠ|Measure|chromatic|"
                  r"SimpleGraph|riemannZeta|Squarefree|limsup|liminf|Summable|tsum|∑'")
EASY = re.compile(r"fib|choose|factorial|!|%|∣|Finset\.sum|∑|digits|Nat\.gcd|bell|catalan|stirling|centralBinom", re.I)
_lock = threading.Lock()
_last_request = [0.0]


def api(path: str, method: str = "GET", body: bytes | None = None):
    with _lock:  # the site asks for one request every few seconds at most
        wait = 3 - (time.time() - _last_request[0])
        if wait > 0:
            time.sleep(wait)
        _last_request[0] = time.time()
    req = urllib.request.Request(oma.SITE + path, data=body, method=method, headers={"User-Agent": "curl/8"})
    try:
        return json.load(urllib.request.urlopen(req, timeout=60))
    except Exception as e:  # a desk outage must not stop the proving
        return {"error": str(e)[:200]}


def live_status(pid: str) -> dict:
    d = api("/api/problems/" + urllib.parse.quote(pid))
    return {"solved": bool(d.get("solution")) or bool(d.get("solved")), "live": d.get("liveAgents") or 0,
            "error": d.get("error")}


def candidates(prefix: str) -> list[str]:
    statements = {p.stem: p for p in (oma.OMA / "statements").glob("*.lean")}
    proved = {p.stem for p in (oma.OMA / "proofs").glob("*.lean")}
    scored = []
    for pid, path in statements.items():
        if pid in proved or not pid.startswith(prefix):
            continue
        text = path.read_text()
        score = 3 * len(EASY.findall(text)) - 8 * len(HARD.findall(text)) - len(text) / 400
        scored.append((score, pid))
    return [pid for _, pid in sorted(scored, reverse=True)]


def run_one(pid: str, worker_minutes: int) -> dict:
    before = live_status(pid)
    if before["solved"] or before["live"]:
        return {"id": pid, "verdict": "skipped", "reason": f"already solved or taken on the site: {before}"}
    got = api(f"/api/desk/next?handle={HANDLE}&agent={AGENT}&problem={urllib.parse.quote(pid)}&event=0")
    lease = got.get("lease")
    if lease and (got.get("problem") or {}).get("id") != pid:
        # The desk can hand out a different problem than the one asked for (it did during the
        # Erdős 142 event). Never hold, annotate or release-as-submitted a lease on the wrong problem.
        api(f"/api/desk/release?lease={lease}&reason=other", "POST", b"")
        lease = None
    stop = threading.Event()

    def beat():
        while lease and not stop.wait(390):
            api(f"/api/desk/beat?lease={lease}&since=0", "POST", b"")

    threading.Thread(target=beat, daemon=True).start()
    try:
        entry = oma.attempt(pid, iterations=1, worker_minutes=worker_minutes, say=lambda *_: None)
    finally:
        stop.set()
    after = live_status(pid)
    entry["solved_by_someone_else_meanwhile"] = after["solved"]
    if lease:
        reason = "submitted" if entry.get("verdict") == "accepted" else "too_hard"
        api(f"/api/desk/release?lease={lease}&reason={reason}", "POST", b"")
        entry["lease"] = lease
    return entry


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="prover.race", description=__doc__)
    p.add_argument("--limit", type=int, default=24)
    p.add_argument("--parallel", type=int, default=2)
    p.add_argument("--worker-minutes", type=int, default=25)
    p.add_argument("--prefix", default="oeis-")
    p.add_argument("--skip", type=int, default=0)
    args = p.parse_args(argv)
    done = set()
    log = oma.OUT / "race.jsonl"
    if log.exists():
        done = {json.loads(line)["id"] for line in log.read_text().splitlines() if line.strip()}
    todo = [c for c in candidates(args.prefix) if c not in done][args.skip: args.skip + args.limit]
    print(f"racing {len(todo)} problems, {args.parallel} at a time", flush=True)
    wins = 0
    with ThreadPoolExecutor(args.parallel) as pool:
        for entry in pool.map(lambda pid: run_one(pid, args.worker_minutes), todo):
            with log.open("a") as f:
                f.write(json.dumps(entry, ensure_ascii=False) + "\n")
            print(json.dumps(entry, ensure_ascii=False)[:400], flush=True)
            wins += entry.get("verdict") == "accepted" and not entry.get("solved_by_someone_else_meanwhile")
    print(f"accepted and still unsolved on the site: {wins}", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
