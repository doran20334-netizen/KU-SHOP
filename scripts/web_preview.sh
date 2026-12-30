#!/usr/bin/env bash
set -euo pipefail

APP="${1:-customer}"
PORT="${2:-8080}"

if [[ "$APP" != "customer" && "$APP" != "merchant" && "$APP" != "admin" ]]; then
  echo "Usage: $0 [customer|merchant|admin] [port]"
  exit 1
fi

cd "$(dirname "$0")/../apps/$APP"
flutter run -d web-server --web-hostname 0.0.0.0 --web-port "$PORT"
