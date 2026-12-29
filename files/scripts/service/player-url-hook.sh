#!/usr/bin/env bash
# Watch the active player's metadata URL with playerctl and run the first
# matching rule from a rules file.
#
# Rules file format (one rule per line):
#   <glob-pattern> <command>
#
# Blank lines and lines starting with '#' are ignored. Patterns are shell
# globs matched against the metadata URL (e.g. '*youtube.com/watch*').
# Commands are run with `bash -c`, with the matched URL available as
# $PLAYER_URL and as $1.
set -euo pipefail

RULES="${1:-${XDG_CONFIG_HOME:-$HOME/.config}/player-url-hook/rules}"

if [[ ! -r "$RULES" ]]; then
  echo "player-url-hook: rules file not readable: $RULES" >&2
  exit 1
fi

last_url=""

run_matching_rules() {
  local url="$1"
  local line pattern command

  while IFS= read -r line || [[ -n "$line" ]]; do
    # Ignore leading whitespace for blank/comment detection.
    line="${line#"${line%%[![:space:]]*}"}"
    [[ -z "$line" || "$line" == \#* ]] && continue

    if [[ "$line" =~ ^([^[:space:]]+)[[:space:]]+(.+)$ ]]; then
      pattern="${BASH_REMATCH[1]}"
      command="${BASH_REMATCH[2]}"
    else
      echo "player-url-hook: skipping malformed rule: $line" >&2
      continue
    fi

    # Intentional glob match against the pattern from the rules file.
    # shellcheck disable=SC2053
    if [[ "$url" == $pattern ]]; then
      PLAYER_URL="$url" PLAYER_URL_PATTERN="$pattern" \
        bash -c "$command" bash "$url" &
      return 0
    fi
  done < "$RULES"
}

handle_url() {
  local url="$1"

  if [[ -z "$url" ]]; then
    last_url=""
    return 0
  fi

  [[ "$url" == "$last_url" ]] && return 0
  last_url="$url"

  run_matching_rules "$url"
}

while true; do
  while IFS= read -r url; do
    handle_url "$url"
  done < <(playerctl -p playerctld metadata --follow --format '{{xesam:url}}' 2>/dev/null || true)
  sleep 2
done
