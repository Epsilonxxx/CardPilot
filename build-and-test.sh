#!/bin/bash
set -euo pipefail

PROJECT="CardPilot.xcodeproj"
SCHEME="CardPilot"
DERIVED_DATA_PATH="${DERIVED_DATA_PATH:-$PWD/.build/DerivedData}"

resolve_device_id() {
  local identifier

  identifier="$(xcrun simctl list devices available | awk -F '[()]' '/iPhone/ { print $2; exit }')"
  if [[ -n "${identifier}" ]]; then
    printf '%s' "${identifier}"
    return
  fi

  identifier="$(xcrun simctl list devices available | awk -F '[()]' '/iPad/ { print $2; exit }')"
  if [[ -n "${identifier}" ]]; then
    printf '%s' "${identifier}"
    return
  fi

  echo "No available iOS simulator found." >&2
  exit 1
}

DEVICE_ID="${DEVICE_ID:-$(resolve_device_id)}"
DESTINATION="${DESTINATION:-platform=iOS Simulator,id=${DEVICE_ID}}"

echo "Using destination: ${DESTINATION}"
xcodebuild -list -project "${PROJECT}"
xcodebuild test \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -destination "${DESTINATION}" \
  -derivedDataPath "${DERIVED_DATA_PATH}"
xcodebuild build \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -destination "${DESTINATION}" \
  -derivedDataPath "${DERIVED_DATA_PATH}"
echo "Build and tests completed for ${SCHEME}."
