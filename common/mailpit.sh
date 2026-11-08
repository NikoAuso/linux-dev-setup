#!/bin/bash

# ── Mailpit + servizio systemd utente (cross-distro) ─
# Gira come servizio utente, non di sistema: un solo Mailpit per utente,
# avviato con la sessione (linger per farlo partire anche al boot).
# Esegui con: bash mailpit.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

step "Mailpit (email testing locale)"
# Scarica il binario dalla release taggata invece di eseguire come root uno
# script remoto dal branch 'develop' (mutabile). Stesso approccio di lazygit.sh.
# Versione pinnata + checksum: aggiornali insieme quando bumpi la release.
MAILPIT_VERSION="1.30.3"
MAILPIT_SHA256="6c7af993fb4054def4adfc7c85b40f9570fd6172eaccd0221c4969f2cc7a6294"
# Il servizio sotto punta a /usr/local/bin: conta solo quel binario, non uno
# trovato altrove nel PATH.
if ! has_pinned_version /usr/local/bin/mailpit "$MAILPIT_VERSION" version --no-release-check; then
    curl -fsSLo /tmp/mailpit.tar.gz \
        "https://github.com/axllent/mailpit/releases/download/v${MAILPIT_VERSION}/mailpit-linux-amd64.tar.gz"
    verify_sha256 /tmp/mailpit.tar.gz "$MAILPIT_SHA256"
    tar xf /tmp/mailpit.tar.gz -C /tmp mailpit
    sudo install /tmp/mailpit /usr/local/bin
    rm -f /tmp/mailpit.tar.gz /tmp/mailpit
fi

# Servizio systemd utente: un unico Mailpit per utente, nessun processo di
# sistema che possa entrare in conflitto sulla porta con quello della sessione.
mkdir -p "$HOME/.config/systemd/user"
tee "$HOME/.config/systemd/user/mailpit.service" > /dev/null << 'EOF'
[Unit]
Description=Mailpit - Email testing tool
After=network.target

[Service]
# UI (con tutte le mail) solo su localhost. SMTP su tutte le interfacce: i
# container Docker lo raggiungono via host.docker.internal, cioè l'host-gateway
# (172.17.0.1), non il loopback. Mailpit trattiene le mail, non le inoltra.
ExecStart=/usr/local/bin/mailpit --listen 127.0.0.1:8025 --smtp 0.0.0.0:1025
Restart=always

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable mailpit
# restart, non --now: a un rilancio il servizio già attivo deve ripartire con
# unit e binario aggiornati.
systemctl --user restart mailpit
# Linger: fa partire il servizio utente al boot, non solo al primo login.
loginctl enable-linger "$USER" >/dev/null 2>&1 || true
ok "Mailpit installato — UI su http://localhost:8025 | SMTP su porta 1025 (raggiungibile dai container)"
