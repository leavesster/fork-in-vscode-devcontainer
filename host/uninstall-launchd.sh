#!/usr/bin/env bash
set -euo pipefail

LABEL="com.local.fork-bridge"
UID_VALUE="$(id -u)"
PLIST_PATH="$HOME/Library/LaunchAgents/${LABEL}.plist"

launchctl bootout "gui/${UID_VALUE}" "$PLIST_PATH" 2>/dev/null || true
rm -f "$PLIST_PATH"

echo "Stopped and removed: ${LABEL}"
echo "Removed plist: ${PLIST_PATH}"

