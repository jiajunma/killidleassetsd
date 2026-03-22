#!/bin/sh
# Install killidleassetsd on macOS
# Usage: sudo ./install.sh

set -e

if [ "$(id -u)" -ne 0 ]; then
    echo "Error: must run as root (use sudo)" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DAEMON_NAME="killidleassetsd"
SRC="${SCRIPT_DIR}/src/${DAEMON_NAME}"
DST="/usr/local/bin/${DAEMON_NAME}"
CRON_ENTRY="@reboot /usr/local/bin/${DAEMON_NAME} start"

# Stop existing daemon if running
if [ -x "$DST" ]; then
    echo "Stopping existing daemon..."
    "$DST" stop 2>/dev/null || true
fi

# Create /usr/local/bin if needed
/bin/mkdir -p /usr/local/bin

# Install binary
echo "Installing ${DST}..."
/bin/cp "$SRC" "$DST"
/usr/sbin/chown root:wheel "$DST"
/bin/chmod 755 "$DST"

# Set up cron @reboot entry in root's crontab
echo "Setting up cron job..."
(crontab -l 2>/dev/null | grep -v "${DAEMON_NAME}" ; echo "$CRON_ENTRY") | crontab -

# Start daemon now
echo "Starting daemon..."
"$DST" start

echo ""
echo "Done! ${DAEMON_NAME} is installed and running."
echo "  Status:    sudo ${DAEMON_NAME} status"
echo "  Uninstall: sudo ./uninstall.sh"
