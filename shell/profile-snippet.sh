#!/usr/bin/env bash
# Optional ~/.profile snippet: rebuild PATH through path-guard when present.
# Usage: . "$HOME/src/path-guard/shell/profile-snippet.sh"

if command -v path-guard >/dev/null 2>&1; then
  _pg_clean="$(path-guard --dry-run 2>/dev/null || true)"
  if [ -n "$_pg_clean" ]; then
    PATH="$_pg_clean"
    export PATH
  fi
  unset _pg_clean
fi
