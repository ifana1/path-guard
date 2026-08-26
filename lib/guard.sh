# shellcheck shell=bash
# Shared helpers for path-guard. Source this file, do not execute it.

PG_VERSION="0.3.0"

pg_trim() {
  local value="$1"
  value="${value#"${value%%[![:space:]]*}"}"
  value="${value%"${value##*[![:space:]]}"}"
  printf '%s' "$value"
}

pg_cfg_get() {
  # pg_cfg_get <file> <key> <fallback>
  local file="$1" key="$2" fallback="$3" line value
  if [ ! -f "$file" ]; then
    printf '%s' "$fallback"
    return 0
  fi
  while IFS= read -r line || [ -n "$line" ]; do
    line="$(pg_trim "$line")"
    case "$line" in
      '' | '#'*) continue ;;
    esac
    if [ "${line%%:*}" = "$key" ]; then
      value="${line#*:}"
      value="${value%%#*}"
      value="$(pg_trim "$value")"
      value="${value#\"}"
      value="${value%\"}"
      printf '%s' "$value"
      return 0
    fi
  done < "$file"
  printf '%s' "$fallback"
}

pg_entries() {
  # pg_entries <path-string> <separator>: one non-empty entry per line
  local raw="$1" sep="$2" entry
  local IFS="$sep"
  for entry in $raw; do
    entry="$(pg_trim "$entry")"
    [ -n "$entry" ] || continue
    printf '%s\n' "$entry"
  done
}

pg_normalize() {
  local entry="$1"
  while [ "${#entry}" -gt 1 ] && [ "${entry%/}" != "$entry" ]; do
    entry="${entry%/}"
  done
  printf '%s' "$entry"
}

pg_join() {
  local sep="$1" item out=""
  shift
  for item in "$@"; do
    if [ -z "$out" ]; then
      out="$item"
    else
      out="$out$sep$item"
    fi
  done
  printf '%s' "$out"
}

pg_json_escape() {
  local value="$1"
  value="${value//\\/\\\\}"
  value="${value//\"/\\\"}"
  printf '%s' "$value"
}

pg_json_list() {
  local out="" item first=1
  for item in "$@"; do
    if [ "$first" -eq 1 ]; then
      first=0
    else
      out="$out,"
    fi
    out="$out\"$(pg_json_escape "$item")\""
  done
  printf '[%s]' "$out"
}
