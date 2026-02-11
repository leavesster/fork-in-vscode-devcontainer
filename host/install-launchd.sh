#!/usr/bin/env bash
set -euo pipefail

LABEL="com.local.fork-bridge"
UID_VALUE="$(id -u)"
PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PLIST_PATH="$HOME/Library/LaunchAgents/${LABEL}.plist"
LOG_DIR="$HOME/Library/Logs"
OUT_LOG="$LOG_DIR/fork-bridge.out.log"
ERR_LOG="$LOG_DIR/fork-bridge.err.log"

PORT="${FORK_BRIDGE_PORT:-46666}"
TOKEN="${FORK_BRIDGE_TOKEN:-}"

mkdir -p "$HOME/Library/LaunchAgents" "$LOG_DIR"

token_block=""
if [[ -n "$TOKEN" ]]; then
  token_block="    <key>FORK_BRIDGE_TOKEN</key>
    <string>${TOKEN}</string>"
fi

cat >"$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${LABEL}</string>

  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/env</string>
    <string>node</string>
    <string>${PROJECT_ROOT}/host/fork-bridge.mjs</string>
  </array>

  <key>WorkingDirectory</key>
  <string>${PROJECT_ROOT}</string>

  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
    <key>FORK_BRIDGE_PORT</key>
    <string>${PORT}</string>
${token_block}
  </dict>

  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>

  <key>StandardOutPath</key>
  <string>${OUT_LOG}</string>
  <key>StandardErrorPath</key>
  <string>${ERR_LOG}</string>
</dict>
</plist>
EOF

launchctl bootout "gui/${UID_VALUE}" "$PLIST_PATH" 2>/dev/null || true
launchctl bootstrap "gui/${UID_VALUE}" "$PLIST_PATH"
launchctl enable "gui/${UID_VALUE}/${LABEL}"
launchctl kickstart -k "gui/${UID_VALUE}/${LABEL}"

echo "Installed and started: ${LABEL}"
echo "Plist: ${PLIST_PATH}"
echo "Out log: ${OUT_LOG}"
echo "Err log: ${ERR_LOG}"

