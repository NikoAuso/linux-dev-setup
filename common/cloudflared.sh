#!/bin/bash

# ── cloudflared (binario da GitHub, cross-distro) ─
# Tunnel HTTPS verso i siti locali, es. per provarli dal telefono:
#     cloudflared tunnel --url http://localhost:8000
# Esegui con: bash cloudflared.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

# Versione pinnata + checksum per architettura: aggiornali insieme quando bumpi la release.
CLOUDFLARED_VERSION="2026.10.7"
case "$(uname -m)" in
    x86_64)  CLOUDFLARED_ARCH=amd64; CLOUDFLARED_SHA256="1f99fb518b83dec2ba8d870a7cc991d82a77e6196295a3d2754ba17ab9f91872" ;;
    aarch64) CLOUDFLARED_ARCH=arm64; CLOUDFLARED_SHA256="3df43aedc9ff291d1735b5cb576cb97e0b157488796db2e32b28aecabb445775" ;;
    *)       info "Architettura $(uname -m) non supportata: cloudflared saltato"; exit 0 ;;
esac

if has_pinned_version /usr/local/bin/cloudflared "$CLOUDFLARED_VERSION"; then
    ok "cloudflared $CLOUDFLARED_VERSION già installato"
    exit 0
fi

# Cartella privata, non /tmp condivisa: il binario finisce in /usr/local/bin via sudo
TMP_DIR="$(mktemp -d)"
curl -fsSLo "$TMP_DIR/cloudflared" \
    "https://github.com/cloudflare/cloudflared/releases/download/${CLOUDFLARED_VERSION}/cloudflared-linux-${CLOUDFLARED_ARCH}"
verify_sha256 "$TMP_DIR/cloudflared" "$CLOUDFLARED_SHA256"
sudo install -m 0755 "$TMP_DIR/cloudflared" /usr/local/bin/cloudflared
rm -rf "$TMP_DIR"
ok "cloudflared installato — tunnel HTTPS al volo con 'cloudflared tunnel --url http://localhost:<porta>'"
