#!/bin/sh
# Uninstall killidleassetsd from macOS
# Usage: sudo ./uninstall.sh

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "Error: must run as root (use sudo)" >&2
    exit 1
fi

DAEMON_NAME="killidleassetsd"
BIN_PATH="/usr/local/bin/${DAEMON_NAME}"
PID_FILE="/var/run/${DAEMON_NAME}.pid"
LOG_FILE="/var/log/${DAEMON_NAME}.log"

# Stop daemon
if [ -x "$BIN_PATH" ]; then
    echo "Stopping daemon..."
    "$BIN_PATH" stop 2>/dev/null || true
fi

# Remove cron entry
echo "Removing cron job..."
(crontab -l 2>/dev/null | grep -v "${DAEMON_NAME}") | crontab - 2>/dev/null || true

# Remove files
echo "Removing files..."
[ -f "$BIN_PATH" ] && /bin/rm "$BIN_PATH" && echo "  Removed $BIN_PATH"
[ -f "$PID_FILE" ] && /bin/rm "$PID_FILE" && echo "  Removed $PID_FILE"
[ -f "$LOG_FILE" ] && /bin/rm "$LOG_FILE" && echo "  Removed $LOG_FILE"

# Forget package receipt if installed via pkg
/usr/sbin/pkgutil --forget "com.github.hoxide.${DAEMON_NAME}" 2>/dev/null || true

echo ""
echo "Done! ${DAEMON_NAME} has been completely removed."
