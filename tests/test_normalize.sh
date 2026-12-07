#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../lib/guard.sh
. "$ROOT_DIR/lib/guard.sh"

check() {
  if [ "$2" = "$3" ]; then
    printf 'ok   %s\n' "$1"
  else
    printf 'FAIL %s: %s != %s\n' "$1" "$2" "$3"
    exit 1
  fi
}

check "root survives normalization" "/" "$(pg_normalize "/")"
check "double slash trimmed" "/usr/local" "$(pg_normalize "/usr/local//")"
check "empty entries dropped" "one" "$(pg_entries ":one::" ":")"
check "single entry join" "/bin" "$(pg_join ":" "/bin")"
