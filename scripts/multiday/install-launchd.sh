#!/usr/bin/env bash
# Install a LaunchAgent that runs run-day.sh around 10:00 local every day.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
LABEL="com.vitornania.grocerylist.multiday"
PLIST="$HOME/Library/LaunchAgents/${LABEL}.plist"
RUNNER="$SCRIPT_DIR/run-day.sh"
LOG_OUT="$SCRIPT_DIR/launchd.out.log"
LOG_ERR="$SCRIPT_DIR/launchd.err.log"

chmod +x "$SCRIPT_DIR"/*.sh

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>/bin/bash</string>
    <string>${RUNNER}</string>
  </array>
  <key>WorkingDirectory</key>
  <string>${ROOT}</string>
  <key>StartCalendarInterval</key>
  <dict>
    <key>Hour</key>
    <integer>10</integer>
    <key>Minute</key>
    <integer>0</integer>
  </dict>
  <key>StandardOutPath</key>
  <string>${LOG_OUT}</string>
  <key>StandardErrorPath</key>
  <string>${LOG_ERR}</string>
  <key>RunAtLoad</key>
  <false/>
</dict>
</plist>
EOF

launchctl bootout "gui/$(id -u)/${LABEL}" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "$PLIST"
launchctl enable "gui/$(id -u)/${LABEL}" 2>/dev/null || true

echo "Installed LaunchAgent: $PLIST"
echo "Runs ~10:00 local daily → $RUNNER"
echo "Manual: $RUNNER"
echo "Uninstall: $SCRIPT_DIR/uninstall-launchd.sh"
