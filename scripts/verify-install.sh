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
  bot/profile.json
  bot/profile.md
  skills/bootstrap/SKILL.md
  briefs/swe-builder.md
  briefs/arch-reviewer.md
  briefs/qa-verifier.md
  templates/ready-lock.md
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
if [ "$fail" -eq 0 ]; then
  echo "RESULT: PASS"
  exit 0
else
  echo "RESULT: FAIL"
  exit 1
fi
