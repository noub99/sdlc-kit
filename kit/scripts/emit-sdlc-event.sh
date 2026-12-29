#!/usr/bin/env bash
# Emit an optional SDLC Live telemetry event.
# Usage: emit-sdlc-event.sh <repo> <issue_or_pr> <step> <status> <actor> [summary]
# No-op (exit 0, silent) when SDLC_LIVE_URL is unset or empty.
# Never fails the calling workflow step.

if [ -z "${SDLC_LIVE_URL:-}" ]; then
  exit 0
fi

if [ "$#" -lt 5 ]; then
  echo "usage: $0 <repo> <issue_or_pr> <step> <status> <actor> [summary]" >&2
  exit 0
fi

repo="$1"
ref="$2"
step="$3"
status="$4"
actor="$5"
summary="${6:-}"
timestamp="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

json_escape() {
  local s="$1"
  s="${s//\\/\\\\}"
  s="${s//\"/\\\"}"
  s="${s//$'\n'/\\n}"
  s="${s//$'\r'/\\r}"
  s="${s//$'\t'/\\t}"
  printf '%s' "$s"
}

payload=$(printf '{"repo":"%s","ref":"%s","step":"%s","status":"%s","actor":"%s","summary":"%s","timestamp":"%s"}' \
  "$(json_escape "$repo")" \
  "$(json_escape "$ref")" \
  "$(json_escape "$step")" \
  "$(json_escape "$status")" \
  "$(json_escape "$actor")" \
  "$(json_escape "$summary")" \
  "$timestamp")

url="${SDLC_LIVE_URL%/}/api/events"

if [ -n "${SDLC_LIVE_TOKEN:-}" ]; then
  curl -sS -o /dev/null --max-time 5 -X POST "$url" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer ${SDLC_LIVE_TOKEN}" \
    --data "$payload" >/dev/null 2>&1 || true
else
  curl -sS -o /dev/null --max-time 5 -X POST "$url" \
    -H "Content-Type: application/json" \
    --data "$payload" >/dev/null 2>&1 || true
fi

exit 0
