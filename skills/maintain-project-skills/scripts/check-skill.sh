#!/usr/bin/env bash
# Mechanical checks for one agent skill folder. Read-only.
# Usage: check-skill.sh <skill-folder>
# Prints OK: or FAIL: lines; exits 1 when any check failed, 2 on bad usage.
set -u

[ "$#" -eq 1 ] || { echo "usage: ${0##*/} <skill-folder>" >&2; exit 2; }
dir=${1%/}
[ -d "$dir" ] || { echo "FAIL: $dir is not a folder"; exit 1; }
f="$dir/SKILL.md"
[ -f "$f" ] || { echo "FAIL: $dir has no SKILL.md"; exit 1; }

fails=0
ok()   { printf 'OK:   %s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*"; fails=$((fails + 1)); }

frontmatter() { awk 'NR==1 && $0!="---" {exit} NR>1 && /^---$/ {exit} NR>1' "$1"; }
field() { frontmatter "$1" | awk -v k="$2" '
  $0 ~ "^"k":" { sub("^"k":[ ]*", ""); v=$0; getline nx
    while (nx ~ /^[ ]+[^ ]/ && nx !~ /^[a-z-]+:/) { v = v " " nx; if ((getline nx) <= 0) break }
    gsub(/^[>|][-+]? */, "", v); gsub(/^["\047]|["\047]$/, "", v); print v; exit }'; }

if awk 'NR==1 {if ($0!="---") exit 1; next} /^---$/ {c=1; exit} END {if (!c) exit 1}' "$f"; then
  ok "frontmatter delimited"
else
  fail "SKILL.md must start with a --- frontmatter block that closes with ---"
fi

base=$(basename "$(cd -- "$dir" && pwd)")
name=$(field "$f" name)
if [ -z "$name" ]; then fail "no name field"
elif [ "$name" != "$base" ]; then fail "name '$name' does not match folder '$base'"
elif ! printf '%s' "$name" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' || [ ${#name} -gt 64 ]; then
  fail "name '$name' must be lowercase letters, digits and single hyphens, at most 64 characters"
else ok "name '$name' valid and matches folder"; fi

dl=$(field "$f" description | tr -d '\n' | wc -c | tr -d ' ')
if [ "$dl" -ge 1 ] && [ "$dl" -le 1024 ]; then ok "description $dl chars"
else fail "description $dl chars (1-1024)"; fi

if frontmatter "$f" | grep -q '^compatibility:'; then
  cl=$(field "$f" compatibility | tr -d '\n' | wc -c | tr -d ' ')
  if [ "$cl" -ge 1 ] && [ "$cl" -le 500 ]; then ok "compatibility $cl chars"
  else fail "compatibility $cl chars (1-500)"; fi
fi

ln=$(wc -l < "$f" | tr -d ' ')
if [ "$ln" -le 500 ]; then ok "SKILL.md $ln lines"; else fail "SKILL.md $ln lines (keep under 500)"; fi

missing=0
while IFS= read -r ref; do
  case "$ref" in *'<'*|*'*'*) continue;; esac
  [ -e "$dir/$ref" ] || { fail "names missing file $ref"; missing=1; }
done < <({ find "$dir" -name '*.md' -exec grep -ohE '`references/[^` ]+`' {} +
           grep -oE '`scripts/[^` ]+`' "$f"; } | tr -d '`' | sort -u)
[ "$missing" -eq 0 ] && ok "backticked references/ paths and SKILL.md scripts/ paths resolve"

while IFS= read -r s; do
  if bash -n "$s" 2>/dev/null; then ok "Bash syntax: ${s#"$dir"/}"; else fail "Bash syntax: ${s#"$dir"/}"; fi
done < <(find "$dir" -name '*.sh' -type f)

echo
if [ "$fails" -eq 0 ]; then echo "all checks passed"; else echo "$fails check(s) failed"; exit 1; fi
