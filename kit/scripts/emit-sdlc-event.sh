#!/usr/bin/env bash
# Report one event to the optional war room. scripts/sdlc calls this for every move.
# Usage: emit-sdlc-event.sh <repo> <issue> <step> <status> <actor> [summary]
# Optional details, as variables: SDLC_TITLE, SDLC_ARTIFACT, SDLC_ROLE, SDLC_RUNTIME
# No-op (exit 0, silent) when SDLC_LIVE_URL is unset or empty.
# Never fails the calling workflow step. SDLC_LIVE_VERBOSE=1 says when a report did not arrive.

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
  printf '%s' "$s" | tr -d '\000-\037'
}

details=""
add_detail() {
  if [ -n "$2" ]; then details="$details${details:+,}\"$1\":\"$(json_escape "$2")\""; fi
}
add_detail title "${SDLC_TITLE:-}"
add_detail artifact "${SDLC_ARTIFACT:-}"
add_detail role "${SDLC_ROLE:-}"
add_detail runtime "${SDLC_RUNTIME:-}"

payload=$(printf '{"repo":"%s","ref":"%s","step":"%s","status":"%s","actor":"%s","summary":"%s","timestamp":"%s","details":{%s}}' \
  "$(json_escape "$repo")" \
  "$(json_escape "$ref")" \
  "$(json_escape "$step")" \
  "$(json_escape "$status")" \
  "$(json_escape "$actor")" \
  "$(json_escape "$summary")" \
  "$timestamp" \
  "$details")

url="${SDLC_LIVE_URL%/}/api/events"

auth=()
if [ -n "${SDLC_LIVE_TOKEN:-}" ]; then auth=(-H "Authorization: Bearer ${SDLC_LIVE_TOKEN}"); fi

if ! curl -fsS -o /dev/null --max-time 5 -X POST "$url" -H "Content-Type: application/json" \
  ${auth[@]+"${auth[@]}"} --data "$payload" >/dev/null 2>&1 && [ -n "${SDLC_LIVE_VERBOSE:-}" ]; then
  echo "The war room did not get this report. If you have its war_room_report_event tool, send it this: $payload" >&2
fi

exit 0
