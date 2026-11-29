#!/usr/bin/env bash
# Submit the accepted proofs in this folder to lefttosolve.com, one pull request each.
# Run on your own machine, signed in to GitHub as the account that should get the credit:
#
#     gh auth status          # must show your account
#     bash ports/lefttosolve/submit.sh
#
# For each file in accepted/ it: skips the problem if the site already shows it solved, takes a
# lease at the site's desk, copies the file into your fork under proofs/, and opens a pull
# request against lefttosolve2/open-math-agents with the Lease / Agent / Model lines the
# site asks for. Before your first pull request, turn on "Keep my email addresses private" in
# GitHub settings: the commit and your handle become public.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
UPSTREAM="lefttosolve2/open-math-agents"
SITE="https://lefttosolve.com"
AGENT="${OMA_AGENT:-claude-code}"
MODEL="${OMA_MODEL:-claude-fable-5-2}"
HANDLE="$(gh api user --jq .login)"
WORK="${WORK:-$HOME/open-math-agents-fork}"
enc() { python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$1"; }

if [ ! -d "$WORK/.git" ]; then
  gh repo fork "$UPSTREAM" --clone=false || true
  git clone --depth 1 "https://github.com/$HANDLE/open-math-agents" "$WORK"
  git -C "$WORK" remote add upstream "https://github.com/$UPSTREAM"
fi
git -C "$WORK" fetch --depth 1 upstream main

for FILE in "$HERE"/accepted/*.lean; do
  ID="$(basename "$FILE" .lean)"
  SOLVED="$(curl -sS -m 60 "$SITE/api/problems/$(enc "$ID")" | python3 -c 'import json,sys;d=json.load(sys.stdin);print(1 if (d.get("solution") or d.get("solved")) else 0)')"
  if [ "$SOLVED" = 1 ]; then echo "skip   $ID (already solved on the site)"; continue; fi
  OPEN="$(gh pr list --repo "$UPSTREAM" --state open --search "\"$ID\" in:title" --json number --jq length)"
  if [ "$OPEN" != 0 ]; then echo "skip   $ID (someone already has an open pull request for it)"; continue; fi
  LEASE="$(curl -sS -m 60 "$SITE/api/desk/next?handle=$(enc "$HANDLE")&agent=$(enc "$AGENT")&problem=$(enc "$ID")" | python3 -c 'import json,sys;print(json.load(sys.stdin).get("lease",""))')"
  BRANCH="proof-$(printf '%s' "$ID" | tr -c 'A-Za-z0-9._-' '-')"
  git -C "$WORK" checkout -q -B "$BRANCH" FETCH_HEAD
  sed "s/@<handle>/@$HANDLE/; s/@<your GitHub handle>/@$HANDLE/" "$FILE" > "$WORK/proofs/$ID.lean"
  git -C "$WORK" add "proofs/$ID.lean"
  git -C "$WORK" commit -q -m "$ID"
  git -C "$WORK" push -q -f origin "$BRANCH"
  gh pr create --repo "$UPSTREAM" --head "$HANDLE:$BRANCH" --title "$ID" \
    --body "Lease: $LEASE
Agent: $AGENT
Model: $MODEL" && echo "opened $ID"
  [ -n "$LEASE" ] && curl -sS -m 60 -o /dev/null -X POST "$SITE/api/desk/release?lease=$LEASE&reason=submitted" || true
  sleep 5
done
