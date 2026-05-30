#!/usr/bin/env bash
# ============================================================================
# apply-config.sh
# ----------------------------------------------------------------------------
# Reads services.yaml (via render.py), generates:
#   - /etc/nginx/sites-available/${DOMAIN}.conf
#   - /var/www/html/${DOMAIN}/index.html  (dashboard)
#   - /etc/dnsmasq.d/${DOMAIN}.conf  (only when MODE=home)
# and reloads nginx + dnsmasq.
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd nginx
require_cmd python3

SITE_FILE="/etc/nginx/sites-available/${DOMAIN}.conf"
SITE_LINK="/etc/nginx/sites-enabled/${DOMAIN}.conf"
DASHBOARD_ROOT="/var/www/html/${DOMAIN}"
DASHBOARD_FILE="${DASHBOARD_ROOT}/index.html"

sudo test -f "$FULLCHAIN" || die "Certificate missing: $FULLCHAIN — run ./scripts/cert-issue.sh first."
[[ -f "$CERTGEN_DIR/services.yaml" ]] || die "services.yaml missing — copy from services.example.yaml."

# render.py needs python3-yaml
if ! python3 -c "import yaml" 2>/dev/null; then
    die "Missing python3-yaml. Install with: sudo apt install -y python3-yaml"
fi

# render.py reads these from the environment
export DOMAIN EXT_DOMAIN FULLCHAIN PRIVKEY DASHBOARD_ROOT

# --- nginx site ---
TMP_NGINX="$(mktemp)"; trap 'rm -f "$TMP_NGINX" "$TMP_HTML"' EXIT
log "Rendering nginx site config…"
python3 "$SCRIPT_DIR/render.py" --nginx > "$TMP_NGINX"

log "Writing $SITE_FILE (needs sudo)…"
sudo install -m 644 "$TMP_NGINX" "$SITE_FILE"
[[ -L "$SITE_LINK" ]] || sudo ln -s "$SITE_FILE" "$SITE_LINK"

# --- Dashboard HTML ---
TMP_HTML="$(mktemp)"
log "Rendering dashboard HTML…"
python3 "$SCRIPT_DIR/render.py" --dashboard > "$TMP_HTML"

log "Writing $DASHBOARD_FILE…"
sudo mkdir -p "$DASHBOARD_ROOT"
sudo install -m 644 "$TMP_HTML" "$DASHBOARD_FILE"

# If a host-side pi-stats writer is dropping /var/www/html/stats.json,
# expose it under the dashboard root so the live widgets work.
if [[ -f /var/www/html/stats.json ]]; then
    sudo ln -sfn /var/www/html/stats.json "$DASHBOARD_ROOT/stats.json"
fi

# --- nginx syntax check + reload ---
if sudo nginx -t 2>/tmp/nginx-test.log; then
    log "nginx -t OK, reloading…"
    cat /tmp/nginx-test.log
    sudo systemctl reload nginx
else
    cat /tmp/nginx-test.log
    die "nginx syntax error — site not enabled. Inspect: $SITE_FILE"
fi

# --- Show configured subdomains ---
log "Configured services:"
python3 "$SCRIPT_DIR/render.py" --list-names | while read -r name; do
    printf "  → https://%s.%s\n" "$name" "$DOMAIN"
done

# --- dnsmasq (only in home mode) ---
if [[ "$MODE" == "home" ]]; then
    log "Updating dnsmasq…"
    "$SCRIPT_DIR/update-dnsmasq.sh"
fi

log "Done. Dashboard: https://${DOMAIN}/  and  https://www.${DOMAIN}/"
