#!/usr/bin/env sh
set -eu

cleanup() {
  if [ -n "${BACKEND_PID:-}" ]; then kill "$BACKEND_PID" 2>/dev/null || true; fi
  if [ -n "${WATCH_PID:-}" ]; then kill "$WATCH_PID" 2>/dev/null || true; fi
}

trap cleanup INT TERM EXIT

(
  cd backend
  npm run dev
) &
BACKEND_PID=$!

(
  cd smartwatch
  npm run dev
) &
WATCH_PID=$!

wait "$BACKEND_PID" "$WATCH_PID"
