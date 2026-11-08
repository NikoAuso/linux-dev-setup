#!/bin/bash

# ── Tool PHP globali (cross-distro) ──────────
# Richiede composer già installato. Esegui con: bash php-tools.sh
# Solo ciò che serve fuori da un progetto. PHPStan, PHPUnit, php-cs-fixer & co.
# vanno nel require-dev di ogni progetto: globali condividono un solo albero di
# dipendenze (prima o poi in conflitto) e PHPStan non caricherebbe Larastan.

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

step "Tool PHP globali (Pint, laravel/installer)"

composer global require laravel/pint laravel/installer

# La home di Composer non è sempre ~/.config/composer (COMPOSER_HOME o un
# ~/.composer preesistente la spostano): la si chiede a composer stesso.
COMPOSER_BIN="$(composer config --global home)/vendor/bin"
echo "export PATH=\"$COMPOSER_BIN:\$PATH\"" | write_bashrc_d composer
ok "Tool PHP globali installati in $COMPOSER_BIN"
