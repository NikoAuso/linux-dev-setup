#!/bin/bash

# ── Alias sviluppo nel .bashrc (cross-distro) ─
# Esegui con: bash dev-aliases.sh

set -euo pipefail
PART_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$PART_DIR/lib.sh"

step "Alias sviluppo (~/.bashrc.d)"
# PHPStan e php-cs-fixer sono quelli del progetto: il PHPStan globale non
# caricherebbe Larastan né le estensioni dichiarate in composer.json.
write_bashrc_d dev-aliases << 'EOF'
# ── Alias sviluppo ───────────────────────────
alias gs='git status -sb'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git lg'
alias art='php artisan'
alias sail='./vendor/bin/sail'
alias dc='docker compose'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias phpcs='./vendor/bin/php-cs-fixer fix'
alias stan='./vendor/bin/phpstan analyse'
alias pint='./vendor/bin/pint'
alias pest='./vendor/bin/pest'
alias pu='./vendor/bin/phpunit'
EOF
ok "Alias aggiunti"
