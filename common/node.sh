#!/bin/bash

# ── Node.js LTS via nvm (cross-distro) ───────
# Esegui con: bash node.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

step "Node.js LTS (via nvm)"
# PROFILE=/dev/null: l'installer non scrive in .bashrc, il caricamento è sotto
curl -fsSL -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.3/install.sh | PROFILE=/dev/null bash

# nvm non è compatibile con set -e/-u: disattivati solo per questo blocco
set +eu
export NVM_DIR="$HOME/.nvm"
# shellcheck disable=SC1091
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

nvm install --lts
# lts/* segue l'ultima LTS installata; 'node' sarebbe l'ultima Current
nvm alias default 'lts/*'
set -eu

# Login: nvm caricato per intero, così node è nel PATH anche di app grafiche,
# 'bash -lc' e strumenti lanciati dall'IDE, che non leggono .bashrc. GNOME
# passa dalla shell di login all'avvio della sessione. Bash legge
# ~/.bash_profile se c'è (Fedora) al posto di ~/.profile (Ubuntu).
LOGIN_PROFILE="$HOME/.profile"
[ -f "$HOME/.bash_profile" ] && LOGIN_PROFILE="$HOME/.bash_profile"
if ! grep -qF '# nvm (linux-dev-setup)' "$LOGIN_PROFILE" 2>/dev/null; then
    cat >> "$LOGIN_PROFILE" << 'EOF'

# nvm (linux-dev-setup): node nel PATH anche per app grafiche e shell non interattive
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
EOF
fi

# Shell interattive: il comando nvm (una funzione, non ereditata dal login) e
# node anche prima di un nuovo login. Lazy: la prima chiamata inizializza nvm.
write_bashrc_d nvm << 'EOF'
export NVM_DIR="$HOME/.nvm"
_load_nvm() {
  unset -f nvm node npm npx _load_nvm
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
  [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
}
nvm()  { _load_nvm; nvm "$@"; }
node() { _load_nvm; node "$@"; }
npm()  { _load_nvm; npm "$@"; }
npx()  { _load_nvm; npx "$@"; }
EOF
ok "Node.js LTS installato via nvm"
