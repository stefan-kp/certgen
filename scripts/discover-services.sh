#!/usr/bin/env bash
# ============================================================================
# discover-services.sh
# ----------------------------------------------------------------------------
# Scans ../* (sibling directories) for compose.yml / docker-compose.yml,
# extracts container_name and the first published host port, and prints a
# services.yaml-compatible suggestion for each.
#
# Usage:
#   ./scripts/discover-services.sh           # print only
#   ./scripts/discover-services.sh --append  # interactively append to services.yaml
# ============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CERTGEN_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
APPS_DIR="${APPS_DIR:-$(cd "$CERTGEN_DIR/.." && pwd)}"
SERVICES_YAML="$CERTGEN_DIR/services.yaml"

APPEND=0
[[ "${1:-}" == "--append" ]] && APPEND=1

existing_names() {
    [[ -f "$SERVICES_YAML" ]] || return 0
    awk '/^  - name:/ { gsub(/"/, "", $3); print $3 }' "$SERVICES_YAML"
}
mapfile -t EXISTING < <(existing_names)

contains() { local n="$1"; shift; for x in "$@"; do [[ "$x" == "$n" ]] && return 0; done; return 1; }

# Extract first host:port mapping from a compose file (host port only).
first_host_port() {
    local f="$1"
    grep -E '^\s*-\s*"?[0-9]+:[0-9]+"?' "$f" 2>/dev/null \
        | head -1 \
        | sed -E 's/^[^0-9]*([0-9]+):[0-9]+.*/\1/'
}

service_label() {
    local dir="$1" f="$2"
    local cn
    cn=$(grep -E '^\s*container_name:' "$f" 2>/dev/null | head -1 | awk '{print $2}' | tr -d '"' || true)
    [[ -n "$cn" ]] && echo "$cn" && return
    basename "$dir"
}

echo "# Discovered services in $APPS_DIR"
echo "# (Add these to $SERVICES_YAML if you want them proxied)"
echo ""

SUGGESTIONS=()
for d in "$APPS_DIR"/*/; do
    [[ -d "$d" ]] || continue
    name=$(basename "$d")
    [[ "$name" == "certgen" ]] && continue

    f="$d/compose.yml"
    [[ -f "$f" ]] || f="$d/docker-compose.yml"
    [[ -f "$f" ]] || continue

    port=$(first_host_port "$f" || true)
    [[ -z "$port" ]] && { printf "  # %-30s  (no host port found in compose)\n" "$name"; continue; }

    label=$(service_label "$d" "$f")
    # subdomain-safe: lowercase + dashes instead of underscores
    sub=$(echo "$label" | tr '[:upper:]_' '[:lower:]-')

    marker=""
    contains "$sub" "${EXISTING[@]}" && marker=" # already in services.yaml"

    printf "  - name: %-25s # port %s%s\n" "$sub" "$port" "$marker"
    printf "    port: %s\n" "$port"

    [[ -z "$marker" ]] && SUGGESTIONS+=("$sub:$port")
done

if [[ "$APPEND" -eq 1 && "${#SUGGESTIONS[@]}" -gt 0 ]]; then
    echo ""
    echo "--- Append mode ---"
    for s in "${SUGGESTIONS[@]}"; do
        sub="${s%%:*}"; port="${s##*:}"
        read -r -p "Append '$sub' (port $port) to services.yaml? [y/N] " ans
        if [[ "$ans" =~ ^[yY]$ ]]; then
            cat >> "$SERVICES_YAML" <<EOF

  - name: $sub
    port: $port
EOF
            echo "  → appended"
        fi
    done
fi
