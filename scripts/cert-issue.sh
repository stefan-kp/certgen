#!/usr/bin/env bash
# ============================================================================
# cert-issue.sh — fetch the initial wildcard certificate
# ----------------------------------------------------------------------------
# Uses DNS-01 challenge via Cloudflare. Works for both MODE=home and
# MODE=internet — the only requirement is that DOMAIN is hosted on Cloudflare
# and CLOUDFLARE_TOKEN has Zone:DNS:Edit on it.
#
# On the very first run, set LE_STAGING=1 in .env to avoid Let's Encrypt's
# production rate limits while testing.
# ============================================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=_lib.sh
source "$SCRIPT_DIR/_lib.sh"

require_cmd docker

STAGING_FLAG=""
[[ "$LE_STAGING" == "1" ]] && STAGING_FLAG="--staging"

case "$MODE" in
    home|internet) ;;
    *) die "Unknown MODE=$MODE (allowed: home, internet)" ;;
esac

log "MODE=$MODE → DNS-01 challenge via Cloudflare (wildcard *.$DOMAIN)"
ensure_cloudflare_ini

# Base domain (+ wildcard). Optionally extend with an external domain wildcard
# (e.g. a Tailscale-only *.ext.$DOMAIN) so the same cert/lineage covers both.
CERT_DOMAINS=(-d "$DOMAIN" -d "*.$DOMAIN")
if [[ -n "${EXT_DOMAIN:-}" ]]; then
    log "Including external domain in cert: *.$EXT_DOMAIN"
    CERT_DOMAINS+=(-d "*.$EXT_DOMAIN")
fi

docker compose run --rm certbot certonly \
    --non-interactive \
    --agree-tos \
    --email "$LETSENCRYPT_EMAIL" \
    --dns-cloudflare \
    --dns-cloudflare-credentials /cloudflare.ini \
    --dns-cloudflare-propagation-seconds 30 \
    --cert-name "$DOMAIN" \
    "${CERT_DOMAINS[@]}" \
    $STAGING_FLAG

# Certbot creates live/ as root:root 0700 — use sudo to check.
if sudo test -f "$FULLCHAIN"; then
    log "✅ Certificate stored at: $FULLCHAIN"
    log "Next step: ./scripts/apply-config.sh"
else
    die "Certificate was not issued. Check logs: $CERTGEN_DIR/logs/letsencrypt.log"
fi
