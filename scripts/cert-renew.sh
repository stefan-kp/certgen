#!/usr/bin/env bash
# ============================================================================
# cert-renew.sh — renewal check (idempotent, safe for cron/timer)
# ----------------------------------------------------------------------------
# Certbot only renews if the certificate has <30 days left. When the cert is
# actually renewed, nginx is reloaded so it picks up the new key/chain.
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd docker
ensure_cloudflare_ini

log "Renewal check for $DOMAIN ($MODE mode)…"

# Remember the cert's mtime before, so we know whether certbot actually
# replaced it. We can't trust certbot's deploy-hook because the hook runs
# inside the container and can't reload the host nginx.
BEFORE=""
sudo test -f "$FULLCHAIN" && BEFORE=$(sudo stat -c %Y "$FULLCHAIN")

docker compose run --rm certbot renew --non-interactive 2>&1 \
    | tee -a "$CERTGEN_DIR/logs/renew.log"

AFTER=""
sudo test -f "$FULLCHAIN" && AFTER=$(sudo stat -c %Y "$FULLCHAIN")

if [[ -n "$AFTER" && "$AFTER" != "$BEFORE" ]]; then
    log "Certificate was renewed — reloading nginx…"
    sudo systemctl reload nginx || warn "nginx reload failed"
else
    log "No renewal needed (certificate not yet expiring)."
fi

log "Done."
