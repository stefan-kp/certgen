#!/usr/bin/env bash
# Install the certgen renewal unit + timer.
#
# Before running this, edit certgen-renew.service:
#   - User=          → set to the user that owns the certgen directory
#   - WorkingDirectory= and the two log paths → point at your install path
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing unit + timer into /etc/systemd/system/ (needs sudo)…"
sudo install -m 644 "$DIR/certgen-renew.service" /etc/systemd/system/
sudo install -m 644 "$DIR/certgen-renew.timer"   /etc/systemd/system/

sudo systemctl daemon-reload
sudo systemctl enable --now certgen-renew.timer

echo ""
echo "✅ Timer is active. Check status with:"
echo "   systemctl list-timers certgen-renew.timer"
echo "   journalctl -u certgen-renew.service -n 50"
