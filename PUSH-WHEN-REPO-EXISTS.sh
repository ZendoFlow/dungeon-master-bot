#!/usr/bin/env bash
# PUSH-WHEN-REPO-EXISTS.sh
# Push this local repository's main branch to ZendoHealth/dungeon-master-bot once that
# GitHub repository exists. Safe to rerun. Does nothing if the repo is missing.
set -euo pipefail

REPO="ZendoHealth/dungeon-master-bot"
URL="https://github.com/${REPO}.git"
cd "$(dirname "${BASH_SOURCE[0]}")"

if [ -n "$(git status --porcelain)" ]; then
  echo "ERROR: working tree has uncommitted changes; commit first." >&2
  exit 1
fi

if ! gh repo view "$REPO" --json name >/dev/null 2>&1; then
  echo "NOT PUSHED: $REPO does not exist yet or is not visible to this login."
  exit 2
fi

if git remote get-url origin >/dev/null 2>&1; then
  git remote set-url origin "$URL"
else
  git remote add origin "$URL"
fi

git push -u origin main

LIVE_URL="$(gh repo view "$REPO" --json url --jq .url)"
VIS="$(gh repo view "$REPO" --json visibility --jq .visibility)"
LOCAL="$(git rev-parse HEAD)"
REMOTE="$(git ls-remote origin refs/heads/main | cut -f1)"
echo "Live URL: $LIVE_URL"
echo "Visibility: $VIS"
echo "Local HEAD:  $LOCAL"
echo "Remote main: $REMOTE"
if [ "$LOCAL" != "$REMOTE" ]; then
  echo "RESULT: MISMATCH"
  exit 1
fi
echo "RESULT: PUSHED AND VERIFIED"
