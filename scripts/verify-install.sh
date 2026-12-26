#!/usr/bin/env bash
# verify-install.sh - check the Dungeon Master Bot repository files, validate JSON
# manifests, and print byte size + sha8 readbacks (proof before done).
#
# Usage:
#   bash scripts/verify-install.sh [plugin-dir ...]
#
# Optional plugin-dir arguments point at installed plugin roots (for example an
# installed pstack or dungeon-master-pstack). For each one, the script also
# reads back its skills/*/SKILL.md and agents/*.md files.

set -u

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

sha8() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | cut -c1-8
  else
    shasum -a 256 "$1" | cut -c1-8
  fi
}

readback() {
  local f="$1"
  printf '  %-40s %8s bytes  sha8 %s\n' "${f#"$ROOT"/}" "$(wc -c < "$f" | tr -d ' ')" "$(sha8 "$f")"
}

required=(
  LICENSE
  README.md
  .cursor-plugin/plugin.json
  .claude-plugin/plugin.json
  assets/logo.svg
  bot/profile.json
  bot/profile.md
  skills/bootstrap/SKILL.md
  briefs/swe-builder.md
  briefs/arch-reviewer.md
  briefs/qa-verifier.md
  templates/ready-lock.md
  templates/product-document.md
  templates/routines.json
  scripts/verify-install.sh
)

echo "Dungeon Master Bot install check"
echo "Repository root: $ROOT"
echo
echo "Required files:"
for rel in "${required[@]}"; do
  if [ -f "$ROOT/$rel" ]; then
    readback "$ROOT/$rel"
  else
    echo "  MISSING  $rel"
    fail=1
  fi
done

if [ ! -x "$ROOT/scripts/verify-install.sh" ]; then
  echo "  NOTE  scripts/verify-install.sh is not executable (run: chmod +x scripts/verify-install.sh)"
fi

echo
echo "JSON manifests:"
if ! command -v python3 >/dev/null 2>&1; then
  echo "  ERROR  python3 not found; cannot validate JSON"
  fail=1
else
  while IFS= read -r -d '' j; do
    if python3 -m json.tool "$j" >/dev/null 2>&1; then
      printf '  valid    %s\n' "${j#"$ROOT"/}"
    else
      printf '  INVALID  %s\n' "${j#"$ROOT"/}"
      python3 -m json.tool "$j" 2>&1 | sed 's/^/           /'
      fail=1
    fi
  done < <(find "$ROOT" -path "$ROOT/.git" -prune -o -type f -name '*.json' -print0 | sort -z)

  echo
  echo "Profile config keys:"
  if [ -f "$ROOT/bot/profile.json" ]; then
    if python3 - "$ROOT/bot/profile.json" <<'PY'
import json
import sys
path = sys.argv[1]
with open(path, encoding="utf-8") as fh:
    data = json.load(fh)
missing = [key for key in ("productManager", "productDocument", "bootQuestions") if key not in data]
if missing:
    raise SystemExit("missing keys: " + ", ".join(missing))
if not isinstance(data["productDocument"], dict):
    raise SystemExit("productDocument must be an object")
questions = data["bootQuestions"]
if not isinstance(questions, list):
    raise SystemExit("bootQuestions must be an array")
ids = [item.get("id") for item in questions if isinstance(item, dict)]
if ids != ["BQ1", "BQ2", "BQ3", "BQ4"]:
    raise SystemExit("bootQuestions must be ordered BQ1-BQ4")
for item in questions:
    if isinstance(item, dict) and item.get("answered") is False and item.get("answer") is not None:
        raise SystemExit("unanswered bootQuestions must have answer null")
PY
    then
      echo "  valid    bot/profile.json keys productManager, productDocument, bootQuestions"
    else
      echo "  INVALID  bot/profile.json missing or malformed productManager/productDocument/bootQuestions"
      fail=1
    fi
  else
    echo "  MISSING  bot/profile.json"
    fail=1
  fi
fi

echo
echo "Plugin logo:"
if [ -f "$ROOT/assets/logo.svg" ]; then
  if python3 - "$ROOT/assets/logo.svg" <<'PY'
import sys
import xml.etree.ElementTree as ET
path = sys.argv[1]
root = ET.parse(path).getroot()
tag = root.tag.split("}")[-1]
if tag != "svg":
    raise SystemExit("root element is not svg")
if root.get("viewBox") != "0 0 512 512":
    raise SystemExit("viewBox must be 0 0 512 512")
if root.get("width") != "512" or root.get("height") != "512":
    raise SystemExit("width and height must be 512")
PY
  then
    echo "  valid    assets/logo.svg"
  else
    echo "  INVALID  assets/logo.svg"
    fail=1
  fi
else
  echo "  MISSING  assets/logo.svg"
  fail=1
fi

for dir in "$@"; do
  echo
  echo "Installed plugin: $dir"
  if [ ! -d "$dir" ]; then
    echo "  MISSING  directory $dir"
    fail=1
    continue
  fi
  count=0
  while IFS= read -r -d '' f; do
    printf '  %-60s %8s bytes  sha8 %s\n' "${f#"$dir"/}" "$(wc -c < "$f" | tr -d ' ')" "$(sha8 "$f")"
    count=$((count + 1))
  done < <(find "$dir" \( -path '*/skills/*/SKILL.md' -o -path '*/agents/*.md' \) -type f -print0 | sort -z)
  if [ "$count" -eq 0 ]; then
    echo "  WARNING  no skills/*/SKILL.md or agents/*.md found"
    fail=1
  fi
  for m in "$dir/.cursor-plugin/plugin.json" "$dir/plugin.json"; do
    if [ -f "$m" ]; then
      if python3 -m json.tool "$m" >/dev/null 2>&1; then
        printf '  valid    %s\n' "${m#"$dir"/}"
      else
        printf '  INVALID  %s\n' "${m#"$dir"/}"
        fail=1
      fi
    fi
  done
done

echo
echo "PM name scrub (briefs/, templates/, bot/):"
# Build the forbidden tokens without writing them as literals in this script.
pm_a="$(printf 'D%s' 'MP')"
pm_b="$(printf 'P%s' 'MB')"
scrub_hits=0
for dir in briefs templates bot; do
  if [ -d "$ROOT/$dir" ]; then
    while IFS= read -r hit; do
      [ -n "$hit" ] || continue
      echo "  HARDCODED  $hit"
      scrub_hits=1
      fail=1
    done < <(grep -RInE "(^|[^[:alnum:]_])(${pm_a}|${pm_b})([^[:alnum:]_]|$)" "$ROOT/$dir" || true)
  fi
done
if [ "$scrub_hits" -eq 0 ]; then
  echo "  clean    no hardcoded internal PM bot names"
fi

echo
if [ "$fail" -eq 0 ]; then
  echo "RESULT: PASS"
  exit 0
else
  echo "RESULT: FAIL"
  exit 1
fi
