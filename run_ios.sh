#!/usr/bin/env bash
# Run Smart Workout on the iOS Simulator (not a physical device).
# Usage:
#   ./run_ios.sh              # boot simulator (if needed), pub get, pod install, flutter run
#   ./run_ios.sh --setup-only # pub get + pod install only
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

SETUP_ONLY=false
if [[ "${1:-}" == "--setup-only" ]]; then
  SETUP_ONLY=true
fi

echo "==> flutter pub get"
flutter pub get

echo "==> pod install (ios)"
(cd ios && pod install)

if [[ "$SETUP_ONLY" == true ]]; then
  echo "==> setup complete"
  exit 0
fi

# Boot first available iPhone simulator UDID (Apple Silicon / Xcode simctl).
pick_simulator_udid() {
  xcrun simctl list devices available 2>/dev/null \
    | grep -i "iphone" \
    | head -1 \
    | grep -oE '\([A-F0-9-]{36}\)' \
    | tr -d '()'
}

wait_for_flutter_sim() {
  local id
  local i
  for i in $(seq 1 60); do
    # Grab the simulator UUID from `flutter devices` output.
    id=$(flutter devices 2>/dev/null | grep -i simulator | head -1 | grep -oE '[A-F0-9]{8}-([A-F0-9]{4}-){3}[A-F0-9]{12}' | head -1)
    if [[ -n "$id" ]]; then
      echo "$id"
      return 0
    fi
    sleep 1
  done
  return 1
}

echo "==> iOS Simulator"
UDID="$(pick_simulator_udid || true)"
if [[ -z "${UDID:-}" ]]; then
  echo "error: no available iPhone simulator found (install Xcode Simulator runtimes)." >&2
  exit 1
fi

xcrun simctl boot "$UDID" 2>/dev/null || true
open -a Simulator 2>/dev/null || true

echo "==> waiting for Flutter to see simulator..."
DEVICE_ID="$(wait_for_flutter_sim)" || {
  echo "error: Flutter did not detect an iOS Simulator. Open Simulator manually and retry." >&2
  exit 1
}

echo "==> flutter run (simulator: $DEVICE_ID)"
exec flutter run -d "$DEVICE_ID"
