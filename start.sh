#!/bin/sh
set -eu

PUBLISH_PASSWORD="${PUBLISH_PASSWORD:-}"
if [ "${#PUBLISH_PASSWORD}" -lt 8 ]; then
  echo "PUBLISH_PASSWORD must be set to at least 8 characters." >&2
  exit 1
fi

export MTX_AUTHINTERNALUSERS_0_PASS="$PUBLISH_PASSWORD"
if [ -n "${VIEW_PASSWORD:-}" ]; then
  export MTX_AUTHINTERNALUSERS_1_USER=viewer
  export MTX_AUTHINTERNALUSERS_1_PASS="$VIEW_PASSWORD"
fi
case "${RECORD:-no}" in
  yes|true|1) export MTX_PATHDEFAULTS_RECORD=yes ;;
esac
export MTX_PATHDEFAULTS_RECORDDELETEAFTER="${KEEP_RECORDINGS_FOR:-24h}"

mediamtx /app/mediamtx.yml &
media=$!
caddy run --config /app/Caddyfile --adapter caddyfile &
web=$!
trap 'kill $media $web 2>/dev/null' TERM INT

# If either program stops, stop the container so that Railway restarts it.
while kill -0 $media 2>/dev/null && kill -0 $web 2>/dev/null; do
  sleep 2 &
  wait $! || true
done
kill $media $web 2>/dev/null || true
wait || true
exit 1
