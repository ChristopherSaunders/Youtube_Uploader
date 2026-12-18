#!/usr/bin/env bash
# Start YouTube Uploader and open it in your browser.
# Usage: ./bash-start.sh    (press Ctrl+C to stop the app)

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

if ! command -v npm >/dev/null; then
  echo "Node.js was not found. Install version 22.13 or newer from https://nodejs.org" >&2
  exit 1
fi

# Use BASE_URL from the environment, then .env, then the default.
url="${BASE_URL:-}"
if [ -z "$url" ] && [ -f .env ]; then
  url="$(sed -n 's/^BASE_URL=//p' .env | tail -n 1 | tr -d "\r\"'")"
fi
url="${url:-http://localhost:3000}"

if [ ! -d node_modules ]; then
  echo "Installing dependencies, this only happens the first time..."
  npm install --omit=dev || exit 1
fi

open_browser() {
  case "$(uname -s)" in
    MINGW* | MSYS* | CYGWIN*) start "$url" ;;
    Darwin) open "$url" ;;
    *) xdg-open "$url" ;;
  esac
}

# Open the browser once the app answers, checking every second for up to a minute.
(
  for _ in {1..60}; do
    if curl -s -o /dev/null --max-time 2 "$url"; then
      open_browser >/dev/null 2>&1 || echo "Open $url in your browser."
      break
    fi
    sleep 1
  done
) &
opener=$!

# Stop waiting for the app if it exits before it ever answers.
trap 'kill "$opener" 2>/dev/null' EXIT

npm start
