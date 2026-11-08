#!/bin/bash

# ── Estensioni VS Code (cross-distro) ────────
# Richiede il comando 'code' già installato. Esegui con: bash vscode-extensions.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

step "Estensioni VS Code"

# PHP Tools (DEVSENSE) sostituisce Intelephense: insieme vanno in conflitto
# (doppi suggerimenti e diagnostica). Formatta già lui: niente php-cs-fixer.
EXTENSIONS=(
    "devsense.phptools-vscode"
    "xdebug.php-debug"
    "SanderRonde.phpstan-vscode"
    "onecentlin.phpunit-snippets"
    "laravel.vscode-laravel"
    "onecentlin.laravel-blade"
    "mikestead.dotenv"
    "damms005.devdb"
    "eamodio.gitlens"
    "mhutchie.git-graph"
    "ms-azuretools.vscode-containers"
    "ms-vscode-remote.remote-containers"
    "redhat.vscode-yaml"
    "dbaeumer.vscode-eslint"
    "esbenp.prettier-vscode"
    "bradlc.vscode-tailwindcss"
    "ms-python.python"
    "redhat.java"
    "usernamehw.errorlens"
    "streetsidesoftware.code-spell-checker"
    "editorconfig.editorconfig"
    "pkief.material-icon-theme"
    "zhuangtongfa.material-theme"
)

for EXT in "${EXTENSIONS[@]}"; do
    code --install-extension "$EXT" --force || info "Estensione $EXT non installata"
done
ok "Estensioni VS Code installate"
