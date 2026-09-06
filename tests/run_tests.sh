#!/usr/bin/env bash
# Plain-bash test harness for path-guard. No network, no stored fixtures.
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/guard.sh
. "$ROOT_DIR/lib/guard.sh"

pass=0
fail=0

check() {
  local label="$1" expected="$2" actual="$3"
  if [ "$expected" = "$actual" ]; then
    pass=$((pass + 1))
    printf 'ok   %s\n' "$label"
  else
    fail=$((fail + 1))
    printf 'FAIL %s\n  expected: %s\n  actual:   %s\n' "$label" "$expected" "$actual"
  fi
}

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/alpha" "$tmp/beta"

check "normalize keeps root" "/" "$(pg_normalize "/")"
check "normalize strips trailing slashes" "/opt/bin" "$(pg_normalize "/opt/bin///")"
check "entries split on separator" "a
b" "$(pg_entries "a::b:" ":")"
check "join round trip" "a:b:c" "$(pg_join ":" a b c)"

out="$("$ROOT_DIR/bin/path-guard" --path "$tmp/alpha:$tmp/beta:$tmp/alpha/")"
expected="$(printf 'keep  %s\nkeep  %s\ndrop  %s (duplicate)\nclean %s:%s' \
  "$tmp/alpha" "$tmp/beta" "$tmp/alpha" "$tmp/alpha" "$tmp/beta")"
check "text report dedupes entries" "$expected" "$out"

check "dry run prints clean path" "$tmp/alpha:$tmp/beta" \
  "$("$ROOT_DIR/bin/path-guard" --dry-run --path "$tmp/alpha:$tmp/beta:$tmp/alpha")"

out="$("$ROOT_DIR/bin/path-guard" --format json --path "$tmp/alpha:$tmp/alpha")"
case "$out" in
  *'"clean":"'"$tmp/alpha"'"'*) json_clean="ok" ;;
  *) json_clean="$out" ;;
esac
check "json carries clean path" "ok" "$json_clean"

out="$("$ROOT_DIR/bin/path-guard" --path "$tmp/nope")"
case "$out" in
  "warn  $tmp/nope (missing)"*) warn_line="ok" ;;
  *) warn_line="$out" ;;
esac
check "missing directory warns" "ok" "$warn_line"

status=0
"$ROOT_DIR/bin/path-guard" --path "$tmp/nope" --strict >/dev/null 2>&1 || status=$?
check "strict exits 1 on missing dir" "1" "$status"

status=0
"$ROOT_DIR/bin/path-guard" --path "$tmp/nope" >/dev/null 2>&1 || status=$?
check "default mode exits 0" "0" "$status"

cfg="$tmp/path_guard.yml"
printf 'separator: ":"\ndedupe: false\nwarn_missing: false\n' > "$cfg"
out="$("$ROOT_DIR/bin/path-guard" --config "$cfg" --path "$tmp/alpha:$tmp/alpha")"
case "$out" in
  *"clean $tmp/alpha:$tmp/alpha"*) keep_dupes="ok" ;;
  *) keep_dupes="$out" ;;
esac
check "config can disable dedupe" "ok" "$keep_dupes"

printf '\n%d passed, %d failed\n' "$pass" "$fail"
[ "$fail" -eq 0 ]
