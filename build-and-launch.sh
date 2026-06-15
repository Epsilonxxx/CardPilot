#!/bin/bash
set -euo pipefail

PROJECT="CardPilot.xcodeproj"
SCHEME="CardPilot"
BUNDLE_ID="com.example.CardPilot"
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
DESTINATION="platform=iOS Simulator,id=${DEVICE_ID}"
APP_PATH="${DERIVED_DATA_PATH}/Build/Products/Debug-iphonesimulator/CardPilot.app"

echo "Using destination: ${DESTINATION}"
open -a Simulator || true
xcrun simctl boot "${DEVICE_ID}" >/dev/null 2>&1 || true
xcrun simctl bootstatus "${DEVICE_ID}" -b
xcodebuild build \
  -project "${PROJECT}" \
  -scheme "${SCHEME}" \
  -destination "${DESTINATION}" \
  -derivedDataPath "${DERIVED_DATA_PATH}"
xcrun simctl install "${DEVICE_ID}" "${APP_PATH}"
xcrun simctl launch "${DEVICE_ID}" "${BUNDLE_ID}"
echo "Launched ${BUNDLE_ID} on ${DEVICE_ID}."
